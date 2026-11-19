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
};
