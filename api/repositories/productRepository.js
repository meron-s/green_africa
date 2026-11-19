const db = require("../configure/wubFashionDB");
const { serializeRow, serializeRows } = require("../services/sqlHelpers");

const writableFields = [
  "title",
  "slug",
  "description",
  "price",
  "old_price",
  "category",
  "subcategory",
  "brand",
  "quantity",
  "sold",
  "postedbyuserid",
  "store",
  "product_approved",
  "rejection_reason",
  "images",
  "ratings",
  "totalrating",
  "reviews",
  "colors",
  "tags",
  "sizes",
  "unit",
  "attributes",
];

const buildAssignments = (payload, startIndex = 1) => {
  const keys = Object.keys(payload).filter(
    (key) => writableFields.includes(key) && payload[key] !== undefined
  );
  const assignments = keys.map((key, index) => `${key} = $${index + startIndex}`);
  const values = keys.map((key) => {
    // Prevent empty string from causing invalid input syntax for type uuid in Postgres
    if ((key === "store" || key === "postedbyuserid") && payload[key] === "") {
      return null;
    }
    return Array.isArray(payload[key]) || (payload[key] && typeof payload[key] === "object")
      ? JSON.stringify(payload[key])
      : payload[key];
  });

  return { keys, assignments, values };
};

const SYSTEM_ADMIN_DEFAULT = {
  name: "System",
  mobile: "0961647532",
  whatsapp: "0961647532",
  telegram: "0961647532",
};

const attachAdminDetails = (product) => {
  if (!product) return product;

  if (product.storeName) {
    product.store = {
      _id: product.store,
      storeName: product.storeName,
    };
    delete product.storeName;
  }

  const rawFirstname = product.adminFirstname || "";
  const rawLastname = product.adminLastname || "";
  const rawMobile = product.adminMobile || "";
  const rawWhatsapp = product.adminWhatsapp || "";
  const rawTelegram = product.adminTelegram || "";

  let adminName = `${rawFirstname} ${rawLastname}`.trim();
  if (!adminName) {
    adminName = rawFirstname || SYSTEM_ADMIN_DEFAULT.name;
  }
  const adminMobile = (rawMobile && rawMobile.trim()) || SYSTEM_ADMIN_DEFAULT.mobile;
  const adminWhatsapp = (rawWhatsapp && rawWhatsapp.trim()) || adminMobile;
  const adminTelegram = (rawTelegram && rawTelegram.trim()) || adminMobile;

  product.admin = {
    name: adminName,
    mobile: adminMobile,
    whatsapp: adminWhatsapp,
    telegram: adminTelegram,
  };
  product.adminName = adminName;
  product.adminWhatsapp = adminWhatsapp;
  product.adminTelegram = adminTelegram;

  delete product.adminFirstname;
  delete product.adminLastname;
  delete product.adminMobile;

  if (typeof product.attributes === "string") {
    try {
      product.attributes = JSON.parse(product.attributes);
    } catch (_) {
      product.attributes = {};
    }
  } else if (!product.attributes || typeof product.attributes !== "object") {
    product.attributes = {};
  }

  return product;
};

const create = async (payload) => {
  const { keys, values } = buildAssignments(payload);
  const placeholders = keys.map((_, index) => `$${index + 1}`).join(", ");
  const result = await db.query(
    `INSERT INTO products (${keys.join(", ")}) VALUES (${placeholders}) RETURNING id`,
    values
  );

  return findById(result.rows[0].id);
};

const findById = async (id) => {
  const result = await db.query(
    `
      SELECT p.*, s.store_name,
             u.firstname AS admin_firstname,
             u.lastname AS admin_lastname,
             u.mobile AS admin_mobile,
             u.whatsapp AS admin_whatsapp,
             u.telegram AS admin_telegram
      FROM products p
      LEFT JOIN stores s ON s.id = p.store
      LEFT JOIN users u ON u.id = p.postedbyuserid
      WHERE p.id = $1
    `,
    [id]
  );

  const product = serializeRow(result.rows[0]);

  return attachAdminDetails(product);
};

const findAll = async ({
  filters = {},
  orderBy = "p.created_at DESC",
  limit,
  offset = 0,
} = {}) => {
  const whereClauses = [];
  const values = [];

  Object.entries(filters).forEach(([key, value]) => {
    values.push(value);
    if (key === "product_approved") {
      whereClauses.push(`LOWER(p.${key}) = LOWER($${values.length})`);
    } else {
      whereClauses.push(`p.${key} = $${values.length}`);
    }
  });

  let sql = `
    SELECT p.*, s.store_name,
           u.firstname AS admin_firstname,
           u.lastname AS admin_lastname,
           u.mobile AS admin_mobile,
           u.whatsapp AS admin_whatsapp,
           u.telegram AS admin_telegram
    FROM products p
    LEFT JOIN stores s ON s.id = p.store
    LEFT JOIN users u ON u.id = p.postedbyuserid
  `;

  if (whereClauses.length) {
    sql += ` WHERE ${whereClauses.join(" AND ")}`;
  }

  sql += ` ORDER BY ${orderBy}`;

  if (limit !== undefined) {
    values.push(Number(limit));
    sql += ` LIMIT $${values.length}`;
  }

  if (offset) {
    values.push(Number(offset));
    sql += ` OFFSET $${values.length}`;
  }

  const result = await db.query(sql, values);

  return serializeRows(result.rows).map(attachAdminDetails);
};

const count = async (filters = {}) => {
  const whereClauses = [];
  const values = [];

  Object.entries(filters).forEach(([key, value]) => {
    values.push(value);
    if (key === "product_approved") {
      whereClauses.push(`LOWER(${key}) = LOWER($${values.length})`);
    } else {
      whereClauses.push(`${key} = $${values.length}`);
    }
  });

  let sql = `SELECT COUNT(*)::int AS count FROM products`;
  if (whereClauses.length) {
    sql += ` WHERE ${whereClauses.join(" AND ")}`;
  }

  const result = await db.query(sql, values);
  return result.rows[0]?.count || 0;
};

const updateById = async (id, payload) => {
  const { assignments, values } = buildAssignments(payload);

  if (!assignments.length) {
    return findById(id);
  }

  await db.query(
    `UPDATE products SET ${assignments.join(", ")}, updated_at = NOW() WHERE id = $${
      values.length + 1
    }`,
    [...values, id]
  );

  return findById(id);
};

const deleteById = async (id) => {
  const result = await db.query(`DELETE FROM products WHERE id = $1 RETURNING *`, [id]);
  return serializeRow(result.rows[0]);
};

const findByStore = async (storeId) => findAll({ filters: { store: storeId } });

const findByMerchant = async (merchantId, { limit } = {}) =>
  findAll({
    filters: { postedbyuserid: merchantId },
    orderBy: "p.created_at DESC",
    limit,
  });

const countByCategory = async () => {
  const result = await db.query(
    `SELECT category, COUNT(*)::int AS count FROM products WHERE category IS NOT NULL GROUP BY category ORDER BY count DESC`
  );
  return result.rows;
};

const countByCategoryForMerchant = async (merchantId) => {
  const result = await db.query(
    `SELECT category, COUNT(*)::int AS count FROM products WHERE postedbyuserid = $1 AND category IS NOT NULL GROUP BY category ORDER BY count DESC`,
    [merchantId]
  );
  return result.rows;
};

const getProductStats = async () => {
  const countResult = await db.query(`SELECT COUNT(*)::int AS total FROM products`);
  const monthlyResult = await db.query(
    `SELECT
       EXTRACT(MONTH FROM created_at)::int AS month_num,
       COUNT(*)::int AS count
     FROM products
     WHERE created_at >= NOW() - INTERVAL '12 months'
     GROUP BY EXTRACT(MONTH FROM created_at)
     ORDER BY month_num`
  );
  const categoriesResult = await db.query(
    `SELECT category, COUNT(*)::int AS count FROM products WHERE category IS NOT NULL GROUP BY category ORDER BY count DESC`
  );
  return {
    totalProducts: countResult.rows[0]?.total || 0,
    productsByMonth: monthlyResult.rows,
    categoryCounts: categoriesResult.rows,
  };
};

const searchProducts = async ({
  q = "",
  category,
  subcategory,
  minPrice,
  maxPrice,
  brand,
  condition,
  location,
  inStock,
  sort = "relevance",
  page = 1,
  limit = 20,
} = {}) => {
  const whereClauses = ["LOWER(p.product_approved) = 'approved'"];
  const whereValues = [];

  const rawQ = String(q || "").trim();

  if (rawQ) {
    const words = rawQ.split(/\s+/).filter((w) => w.length > 0);
    const tokenClauses = [];

    words.forEach((word) => {
      whereValues.push(`%${word}%`);
      const tokenParam = `$${whereValues.length}`;
      tokenClauses.push(`(
        p.title ILIKE ${tokenParam} OR
        p.brand ILIKE ${tokenParam} OR
        p.category ILIKE ${tokenParam} OR
        p.subcategory ILIKE ${tokenParam} OR
        p.description ILIKE ${tokenParam} OR
        p.attributes::text ILIKE ${tokenParam} OR
        s.store_name ILIKE ${tokenParam} OR
        u.firstname ILIKE ${tokenParam} OR
        u.lastname ILIKE ${tokenParam}
      )`);
    });

    if (tokenClauses.length) {
      whereClauses.push(`(${tokenClauses.join(" AND ")})`);
    }
  }

  if (category && category !== "All" && category.trim()) {
    whereValues.push(category.trim());
    whereClauses.push(`LOWER(p.category) = LOWER($${whereValues.length})`);
  }

  if (subcategory && subcategory !== "All" && subcategory.trim()) {
    whereValues.push(subcategory.trim());
    whereClauses.push(`LOWER(p.subcategory) = LOWER($${whereValues.length})`);
  }

  if (minPrice !== undefined && minPrice !== null && !isNaN(parseFloat(minPrice))) {
    whereValues.push(parseFloat(minPrice));
    whereClauses.push(`p.price >= $${whereValues.length}`);
  }

  if (maxPrice !== undefined && maxPrice !== null && !isNaN(parseFloat(maxPrice)) && parseFloat(maxPrice) > 0) {
    whereValues.push(parseFloat(maxPrice));
    whereClauses.push(`p.price <= $${whereValues.length}`);
  }

  if (brand && brand.trim()) {
    whereValues.push(`%${brand.trim()}%`);
    const brandParam = `$${whereValues.length}`;
    whereClauses.push(`(p.brand ILIKE ${brandParam} OR p.attributes->>'brand' ILIKE ${brandParam})`);
  }

  if (condition && condition.trim()) {
    whereValues.push(`%${condition.trim()}%`);
    const condParam = `$${whereValues.length}`;
    whereClauses.push(`(p.attributes->>'condition' ILIKE ${condParam} OR p.attributes::text ILIKE ${condParam})`);
  }

  if (location && location.trim()) {
    whereValues.push(`%${location.trim()}%`);
    const locParam = `$${whereValues.length}`;
    whereClauses.push(`(p.attributes->>'location' ILIKE ${locParam} OR p.attributes::text ILIKE ${locParam})`);
  }

  if (inStock === true || inStock === "true" || inStock === 1 || inStock === "1") {
    whereClauses.push(`p.quantity > 0`);
  }

  const whereSql = whereClauses.length ? `WHERE ${whereClauses.join(" AND ")}` : "";

  const countSql = `
    SELECT COUNT(*)::int AS total
    FROM products p
    LEFT JOIN stores s ON s.id = p.store
    LEFT JOIN users u ON u.id = p.postedbyuserid
    ${whereSql}
  `;
  const countResult = await db.query(countSql, whereValues);
  const total = countResult.rows[0]?.total || 0;

  const safePage = Math.max(1, parseInt(page, 10) || 1);
  const safeLimit = Math.min(100, Math.max(1, parseInt(limit, 10) || 20));
  const offset = (safePage - 1) * safeLimit;

  const dataValues = [...whereValues];
  let scoreExpression = "0";

  if (rawQ) {
    dataValues.push(rawQ);
    const exactParam = `$${dataValues.length}`;
    dataValues.push(`${rawQ}%`);
    const startsParam = `$${dataValues.length}`;
    dataValues.push(`%${rawQ}%`);
    const containsParam = `$${dataValues.length}`;

    scoreExpression = `(
      CASE WHEN LOWER(p.title) = LOWER(${exactParam}) THEN 120 ELSE 0 END +
      CASE WHEN p.title ILIKE ${startsParam} THEN 60 ELSE 0 END +
      CASE WHEN p.title ILIKE ${containsParam} THEN 40 ELSE 0 END +
      CASE WHEN p.brand ILIKE ${containsParam} THEN 30 ELSE 0 END +
      CASE WHEN p.attributes::text ILIKE ${containsParam} THEN 25 ELSE 0 END +
      CASE WHEN p.category ILIKE ${containsParam} OR p.subcategory ILIKE ${containsParam} THEN 20 ELSE 0 END +
      CASE WHEN s.store_name ILIKE ${containsParam} OR u.firstname ILIKE ${containsParam} OR u.lastname ILIKE ${containsParam} THEN 15 ELSE 0 END +
      CASE WHEN p.description ILIKE ${containsParam} THEN 10 ELSE 0 END
    )`;
  }

  let orderByClause = "p.created_at DESC";
  switch (sort) {
    case "relevance":
      orderByClause = rawQ ? `search_score DESC, p.created_at DESC` : `p.created_at DESC`;
      break;
    case "newest":
      orderByClause = "p.created_at DESC";
      break;
    case "price_asc":
      orderByClause = "p.price ASC, p.created_at DESC";
      break;
    case "price_desc":
      orderByClause = "p.price DESC, p.created_at DESC";
      break;
    case "discount":
      orderByClause = `CASE WHEN p.old_price > p.price THEN ((p.old_price - p.price) / p.old_price) ELSE 0 END DESC, p.created_at DESC`;
      break;
    default:
      orderByClause = rawQ ? `search_score DESC, p.created_at DESC` : `p.created_at DESC`;
      break;
  }

  dataValues.push(safeLimit);
  const limitParam = `$${dataValues.length}`;
  dataValues.push(offset);
  const offsetParam = `$${dataValues.length}`;

  const querySql = `
    SELECT p.*, s.store_name,
           u.firstname AS admin_firstname,
           u.lastname AS admin_lastname,
           u.mobile AS admin_mobile,
           u.whatsapp AS admin_whatsapp,
           u.telegram AS admin_telegram,
           ${scoreExpression} AS search_score
    FROM products p
    LEFT JOIN stores s ON s.id = p.store
    LEFT JOIN users u ON u.id = p.postedbyuserid
    ${whereSql}
    ORDER BY ${orderByClause}
    LIMIT ${limitParam} OFFSET ${offsetParam}
  `;

  const result = await db.query(querySql, dataValues);
  const products = serializeRows(result.rows).map(attachAdminDetails);

  return {
    products,
    total,
    page: safePage,
    limit: safeLimit,
    totalPages: Math.ceil(total / safeLimit),
    hasMore: safePage * safeLimit < total,
  };
};

const getSearchSuggestions = async (q, limit = 8) => {
  const query = String(q || "").trim();
  if (!query) {
    return { suggestions: [] };
  }

  const pattern = `%${query}%`;
  const result = await db.query(
    `SELECT p.id, p.title, p.brand, p.category, p.subcategory, p.price, p.images,
            p.attributes->>'model' AS model,
            (
              CASE WHEN LOWER(p.title) = LOWER($1) THEN 100
                   WHEN p.title ILIKE $2 THEN 60
                   WHEN p.brand ILIKE $2 THEN 40
                   ELSE 20 END
            ) AS rank
     FROM products p
     WHERE LOWER(p.product_approved) = 'approved'
       AND (
         p.title ILIKE $3 OR
         p.brand ILIKE $3 OR
         p.category ILIKE $3 OR
         p.subcategory ILIKE $3 OR
         p.attributes::text ILIKE $3
       )
     ORDER BY rank DESC, p.created_at DESC
     LIMIT $4`,
    [query, `${query}%`, pattern, Math.min(20, limit)]
  );

  const seen = new Set();
  const suggestions = [];

  for (const row of result.rows) {
    const serialized = serializeRow(row);
    if (serialized.title && !seen.has(serialized.title.toLowerCase())) {
      seen.add(serialized.title.toLowerCase());
      suggestions.push({
        type: "product",
        id: serialized.id || serialized._id,
        text: serialized.title,
        category: serialized.category,
        brand: serialized.brand,
        price: serialized.price,
        image: serialized.images?.[0]?.secure_url || serialized.images?.[0]?.url || "",
      });
    }

    if (serialized.brand && serialized.brand.toLowerCase().includes(query.toLowerCase()) && !seen.has(serialized.brand.toLowerCase())) {
      seen.add(serialized.brand.toLowerCase());
      suggestions.push({
        type: "brand",
        text: serialized.brand,
        category: serialized.category,
      });
    }

    if (suggestions.length >= limit) break;
  }

  return { suggestions };
};

const getSearchFilterOptions = async (category = null) => {
  let catFilter = "WHERE LOWER(product_approved) = 'approved'";
  const params = [];
  if (category && category !== "All") {
    params.push(category);
    catFilter += ` AND LOWER(category) = LOWER($${params.length})`;
  }

  const [categoriesRes, brandsRes, priceBoundsRes, locationsRes] = await Promise.all([
    db.query(`SELECT category, COUNT(*)::int AS count FROM products WHERE LOWER(product_approved) = 'approved' GROUP BY category ORDER BY count DESC`),
    db.query(`SELECT brand, COUNT(*)::int AS count FROM products ${catFilter} AND brand IS NOT NULL AND TRIM(brand) <> '' GROUP BY brand ORDER BY count DESC LIMIT 20`, params),
    db.query(`SELECT COALESCE(MIN(price), 0)::float AS min_price, COALESCE(MAX(price), 100000)::float AS max_price FROM products ${catFilter}`, params),
    db.query(`SELECT DISTINCT attributes->>'location' AS location FROM products ${catFilter} AND attributes->>'location' IS NOT NULL AND TRIM(attributes->>'location') <> '' LIMIT 15`, params),
  ]);

  return {
    categories: categoriesRes.rows.map((r) => r.category),
    brands: brandsRes.rows.map((r) => r.brand),
    locations: locationsRes.rows.map((r) => r.location).filter(Boolean),
    minPrice: priceBoundsRes.rows[0]?.min_price || 0,
    maxPrice: priceBoundsRes.rows[0]?.max_price || 100000,
    conditions: ["Brand New", "Brand New Sealed", "Used (Like New)", "Foreign Used (Clean)", "Refurbished"],
  };
};

module.exports = {
  create,
  findById,
  findAll,
  count,
  updateById,
  deleteById,
  findByStore,
  findByMerchant,
  countByCategory,
  countByCategoryForMerchant,
  getProductStats,
  searchProducts,
  getSearchSuggestions,
  getSearchFilterOptions,
};
