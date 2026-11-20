const asyncHandler = require("express-async-handler");
const slugify = require("slugify");
const validateMongoDbId = require("../utils/validateMongoDbId");
const productRepository = require("../repositories/productRepository");
const userRepository = require("../repositories/userRepository");
const { createActivity } = require("../services/activityService");
const { clearCache } = require("../middlewares/cacheMiddleware");

const db = require("../configure/wubFashionDB");

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const isValidUUID = (id) => typeof id === "string" && UUID_REGEX.test(id.trim());

const resolveUniqueSlug = async (title, currentId = null) => {
  const base = slugify(title || "harvest-product", { lower: true, strict: true }) || "harvest-product";
  let slug = base;
  let counter = 1;

  while (true) {
    const existing = await db.query(
      `SELECT id FROM products WHERE slug = $1 ${currentId ? "AND id != $2" : ""} LIMIT 1`,
      currentId ? [slug, currentId] : [slug]
    );
    if (!existing.rows.length) {
      return slug;
    }
    slug = `${base}-${counter++}`;
    if (counter > 30) {
      slug = `${base}-${Date.now().toString(36)}-${Math.floor(Math.random() * 1000)}`;
      break;
    }
  }
  return slug;
};

const resolveValidStoreAndUser = async (rawStore, rawUser) => {
  let storeId = (rawStore && typeof rawStore === "object") ? (rawStore._id || rawStore.id) : rawStore;
  let userId = (rawUser && typeof rawUser === "object") ? (rawUser._id || rawUser.id) : rawUser;

  // 1. Resolve User
  let validUserId = null;
  if (isValidUUID(userId)) {
    const userCheck = await db.query("SELECT id FROM users WHERE id = $1 LIMIT 1", [userId]);
    if (userCheck.rows.length > 0) {
      validUserId = userCheck.rows[0].id;
    }
  }

  // 2. Resolve Store
  let validStoreId = null;
  if (isValidUUID(storeId)) {
    const storeCheck = await db.query("SELECT id, owner_id FROM stores WHERE id = $1 LIMIT 1", [storeId]);
    if (storeCheck.rows.length > 0) {
      validStoreId = storeCheck.rows[0].id;
      if (!validUserId && storeCheck.rows[0].owner_id) {
        validUserId = storeCheck.rows[0].owner_id;
      }
    }
  }

  // If user is still not resolved, check fallback admin/merchant in DB
  if (!validUserId) {
    const fallbackUser = await db.query(
      "SELECT id FROM users WHERE role IN ('merchant', 'superAdmin', 'admin') ORDER BY created_at ASC LIMIT 1"
    );
    if (fallbackUser.rows.length > 0) {
      validUserId = fallbackUser.rows[0].id;
    }
  }

  // If store is still not resolved, try user's owned store
  if (!validStoreId && validUserId) {
    const userStore = await db.query("SELECT id FROM stores WHERE owner_id = $1 LIMIT 1", [validUserId]);
    if (userStore.rows.length > 0) {
      validStoreId = userStore.rows[0].id;
    }
  }

  // If store is still not resolved, get any store in DB
  if (!validStoreId) {
    const anyStore = await db.query("SELECT id, owner_id FROM stores ORDER BY created_at ASC LIMIT 1");
    if (anyStore.rows.length > 0) {
      validStoreId = anyStore.rows[0].id;
      if (!validUserId && anyStore.rows[0].owner_id) {
        validUserId = anyStore.rows[0].owner_id;
      }
    }
  }

  // If absolutely no store exists in DB, create default store
  if (!validStoreId && validUserId) {
    const createdStore = await db.query(
      "INSERT INTO stores (store_name, owner_id, address) VALUES ($1, $2, $3) RETURNING id",
      ["Green Africa Agro-Hub & Input Depot", validUserId, "Addis Ababa, Ethiopia"]
    );
    validStoreId = createdStore.rows[0].id;
  }

  return { validStoreId, validUserId };
};

const parseMaybeJson = (value) => {
  if (typeof value !== "string") {
    return value;
  }

  try {
    return JSON.parse(value);
  } catch (error) {
    return value;
  }
};

const normalizeApprovalStatus = (status) => {
  if (!status) {
    return status;
  }

  const normalized = String(status).trim().toLowerCase();
  if (["approved", "pending", "rejected"].includes(normalized)) {
    return normalized;
  }

  return status;
};

const normalizeImages = (payload) => {
  const parsedImages = parseMaybeJson(payload.images);
  if (Array.isArray(parsedImages)) {
    return parsedImages.map((img) => {
      if (typeof img === "string") {
        return { public_id: img, secure_url: img };
      }
      return {
        public_id: img.public_id || img.publicId || "",
        secure_url: img.secure_url || img.url || "",
      };
    });
  }

  // Backwards compatibility if colors were sent
  const parsedColors = parseMaybeJson(payload.colors);
  if (Array.isArray(parsedColors)) {
    return parsedColors.flatMap((pair) =>
      Array.isArray(pair.images) ? pair.images : []
    );
  }

  return [];
};

const getDefaultUnitForCategory = (category = "") => {
  const c = String(category).toLowerCase();
  if (c.includes("vehicle")) return "vehicle";
  if (c.includes("property")) return "property";
  if (c.includes("phone") || c.includes("tablet")) return "item";
  if (c.includes("electronic")) return "item";
  if (c.includes("furniture") || c.includes("home")) return "item";
  if (c.includes("fruit") || c.includes("vegetable") || c.includes("grain") || c.includes("coffee")) return "kg";
  return "item";
};

const ALL_CATEGORY_SPEC_KEYS = [
  // Vehicles
  "brand",
  "model",
  "year",
  "mileage",
  "fuelType",
  "transmission",
  "engine",
  "condition",
  "location",
  "specs",
  "specifications",
  "features",
  "legalDetails",
  "ownership",
  "warranty",
  // Property
  "propertyType",
  "area",
  "bedrooms",
  "bathrooms",
  // Phones & Tablets
  "storage",
  "ram",
  "batteryHealth",
  // Electronics
  "techSpecs",
  // Furniture & Appliances
  "type",
  "material",
  "dimensions",
  // Fruits & Agriculture
  "freshness",
  "harvestDate",
  "origin",
  "packaging",
  "weight",
  "storageInstructions",
];

const normalizeProductPayload = (body) => {
  const payload = { ...body };
  const images = normalizeImages(payload);
  const ratings = parseMaybeJson(payload.ratings);
  const reviews = parseMaybeJson(payload.reviews);
  const attributes = parseMaybeJson(payload.attributes) || {};

  // Extract category specification keys passed directly at root of payload into attributes
  ALL_CATEGORY_SPEC_KEYS.forEach((key) => {
    if (payload[key] !== undefined && payload[key] !== null) {
      const val = typeof payload[key] === "string" ? payload[key].trim() : payload[key];
      if (val !== "" && attributes[key] === undefined) {
        attributes[key] = val;
      }
    }
  });

  // Cross-compatibility sync
  if (attributes.techSpecs && !attributes.specs) {
    attributes.specs = attributes.techSpecs;
    attributes.specifications = attributes.techSpecs;
  } else if (attributes.specs && !attributes.techSpecs) {
    attributes.techSpecs = attributes.specs;
    attributes.specifications = attributes.specs;
  }
  if (attributes.legalDetails && !attributes.ownership) {
    attributes.ownership = attributes.legalDetails;
  } else if (attributes.ownership && !attributes.legalDetails) {
    attributes.legalDetails = attributes.ownership;
  }

  const rawPrice = payload.price !== undefined ? parseFloat(payload.price) : 0;
  const rawOldPrice = (payload.oldPrice ?? payload.old_price) !== undefined ? parseFloat(payload.oldPrice ?? payload.old_price) : 0;
  const rawQty = payload.quantity !== undefined ? parseInt(payload.quantity, 10) : 0;
  const category = payload.category || "General";
  const unit = (payload.unit && String(payload.unit).trim()) ||
               (attributes.unit && String(attributes.unit).trim()) ||
               getDefaultUnitForCategory(category);
  const brand = (payload.brand && String(payload.brand).trim()) ||
                (attributes.brand && String(attributes.brand).trim()) ||
                "";

  attributes.unit = unit;
  if (brand) {
    attributes.brand = brand;
  }

  return {
    title: payload.title || "Untitled Product",
    slug: payload.slug,
    description: payload.description || payload.title || "Quality verified product on Green Africa Farm marketplace",
    price: !isNaN(rawPrice) && rawPrice >= 0 ? rawPrice : 1,
    old_price: !isNaN(rawOldPrice) && rawOldPrice >= 0 ? rawOldPrice : 0,
    category,
    subcategory: payload.subcategory ?? payload.subCategory ?? category,
    brand,
    quantity: !isNaN(rawQty) && rawQty >= 0 ? rawQty : 0,
    sold: payload.sold || 0,
    postedbyuserid: payload.PostedByuserId || payload.postedbyuserid,
    store: payload.store,
    product_approved: normalizeApprovalStatus(
      payload.ProductApproved || payload.productApproved || "approved"
    ),
    rejection_reason: parseMaybeJson(payload.rejectionReason),
    images,
    ratings: Array.isArray(ratings) ? ratings : [],
    totalrating: payload.totalrating ?? payload.totalRating ?? 0,
    reviews: Array.isArray(reviews) ? reviews : [],
    colors: parseMaybeJson(payload.colors || payload.color) || [],
    tags: payload.tags || [],
    sizes: parseMaybeJson(payload.sizes) || [],
    unit,
    attributes,
  };
};

const createProduct = asyncHandler(async (req, res) => {
  const currentUserId = req.user?._id || req.user?.id || req.body.PostedByuserId || req.body.postedbyuserid;
  const { validStoreId, validUserId } = await resolveValidStoreAndUser(
    req.body.store,
    currentUserId
  );

  const payload = normalizeProductPayload(req.body);
  payload.store = validStoreId;
  payload.postedbyuserid = currentUserId || validUserId;
  payload.slug = await resolveUniqueSlug(payload.title);

  if (!payload.subcategory || !payload.subcategory.trim()) {
    payload.subcategory = payload.category || "General";
  }
  if (!payload.description || !payload.description.trim()) {
    payload.description = payload.title || "Quality verified product on Green Africa Farm marketplace";
  }

  try {
    const newProduct = await productRepository.create(payload);
    clearCache("product");
    clearCache("MerchantdashBoard");
    createActivity({
      action: "Create Product",
      resource: "Product",
      resourceId: newProduct._id,
      user: payload.postedbyuserid,
      details: { title: newProduct.title, price: newProduct.price, category: newProduct.category },
    }).catch((err) => console.error("Activity log error:", err.message));

    return res.status(201).json(newProduct);
  } catch (error) {
    console.error("Failed to create product in repository:", error);
    return res.status(400).json({
      status: "fail",
      message: error.message || "Failed to create product in database",
      error: error.message,
    });
  }
});

const updateProduct = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);

  const existingProduct = await productRepository.findById(req.params.id);
  if (!existingProduct) {
    return res.status(404).json({
      status: "fail",
      message: "Product not found",
    });
  }

  // 1. Category and Subcategory
  const category =
    (req.body.category && String(req.body.category).trim()) ||
    existingProduct.category ||
    "General";
  const subcategory =
    req.body.subcategory ??
    req.body.subCategory ??
    existingProduct.subcategory ??
    category;

  // 2. Title and Unique Slug
  const title =
    (req.body.title && String(req.body.title).trim()) ||
    existingProduct.title ||
    "Untitled Product";
  let slug = existingProduct.slug;
  if (title && title.toLowerCase() !== (existingProduct.title || "").toLowerCase()) {
    slug = await resolveUniqueSlug(title, req.params.id);
  }

  // 3. Description
  const description =
    req.body.description !== undefined && String(req.body.description).trim() !== ""
      ? req.body.description
      : existingProduct.description || "Quality verified product on Green Africa Farm marketplace";

  // 4. Price & Old Price
  let price = existingProduct.price;
  if (req.body.price !== undefined && req.body.price !== null && !isNaN(parseFloat(req.body.price))) {
    const parsedPrice = parseFloat(req.body.price);
    if (parsedPrice >= 0) price = parsedPrice;
  }
  let old_price = existingProduct.old_price ?? existingProduct.oldPrice ?? 0;
  const rawOldPrice = req.body.oldPrice ?? req.body.old_price;
  if (rawOldPrice !== undefined && rawOldPrice !== null && !isNaN(parseFloat(rawOldPrice))) {
    const parsedOldPrice = parseFloat(rawOldPrice);
    if (parsedOldPrice >= 0) old_price = parsedOldPrice;
  }

  // 5. Quantity & Stock
  let quantity = existingProduct.quantity;
  if (req.body.quantity !== undefined && req.body.quantity !== null && !isNaN(parseInt(req.body.quantity, 10))) {
    const parsedQty = parseInt(req.body.quantity, 10);
    if (parsedQty >= 0) quantity = parsedQty;
  }

  // 6. Category-specific specifications / attributes across ALL 6 categories
  const existingAttrs =
    existingProduct.attributes &&
    typeof existingProduct.attributes === "object" &&
    !Array.isArray(existingProduct.attributes)
      ? { ...existingProduct.attributes }
      : {};

  const incomingAttrs = parseMaybeJson(req.body.attributes) || {};

  // If the product's category changed significantly, start with fresh category attributes
  const isCategoryChanged =
    existingProduct.category &&
    category &&
    existingProduct.category.trim().toLowerCase() !== category.trim().toLowerCase();

  const mergedAttributes = isCategoryChanged ? {} : { ...existingAttrs };

  // Apply attributes from incoming attributes object if provided
  if (typeof incomingAttrs === "object" && !Array.isArray(incomingAttrs)) {
    Object.entries(incomingAttrs).forEach(([k, v]) => {
      if (v === null || v === undefined || (typeof v === "string" && v.trim() === "")) {
        // Explicitly cleared by Admin/Merchant
        delete mergedAttributes[k];
      } else {
        mergedAttributes[k] = typeof v === "string" ? v.trim() : v;
      }
    });
  }

  // Apply any category specification keys passed directly at root of request body
  ALL_CATEGORY_SPEC_KEYS.forEach((key) => {
    if (req.body[key] !== undefined) {
      const val = req.body[key];
      if (val === null || (typeof val === "string" && val.trim() === "")) {
        if (!incomingAttrs[key]) {
          delete mergedAttributes[key];
        }
      } else {
        mergedAttributes[key] = typeof val === "string" ? val.trim() : val;
      }
    }
  });

  // Cross-compatibility sync across aliases and platforms
  if (mergedAttributes.techSpecs) {
    mergedAttributes.specs = mergedAttributes.techSpecs;
    mergedAttributes.specifications = mergedAttributes.techSpecs;
  } else if (mergedAttributes.specs) {
    mergedAttributes.techSpecs = mergedAttributes.specs;
    mergedAttributes.specifications = mergedAttributes.specs;
  } else if (mergedAttributes.specifications) {
    mergedAttributes.techSpecs = mergedAttributes.specifications;
    mergedAttributes.specs = mergedAttributes.specifications;
  }

  if (mergedAttributes.legalDetails) {
    mergedAttributes.ownership = mergedAttributes.legalDetails;
  } else if (mergedAttributes.ownership) {
    mergedAttributes.legalDetails = mergedAttributes.ownership;
  }

  const normCat = String(category || "").toLowerCase();
  if (normCat.includes("fruit") || normCat.includes("produce") || normCat.includes("agri")) {
    if (mergedAttributes.storageInstructions && !mergedAttributes.storage) {
      mergedAttributes.storage = mergedAttributes.storageInstructions;
    } else if (mergedAttributes.storage && !mergedAttributes.storageInstructions) {
      mergedAttributes.storageInstructions = mergedAttributes.storage;
    }
  }

  // Effective Unit
  const effectiveUnit =
    (req.body.unit && String(req.body.unit).trim()) ||
    (mergedAttributes.unit && String(mergedAttributes.unit).trim()) ||
    existingProduct.unit ||
    getDefaultUnitForCategory(category);
  mergedAttributes.unit = effectiveUnit;

  // Effective Brand
  const effectiveBrand =
    (req.body.brand && String(req.body.brand).trim()) ||
    (mergedAttributes.brand && String(mergedAttributes.brand).trim()) ||
    existingProduct.brand ||
    "";
  mergedAttributes.brand = effectiveBrand;

  // 7. Seller ownership (Strictly preserve merchant ownership)
  const postedbyuserid =
    existingProduct.postedbyuserid || existingProduct.PostedByuserId;

  // 8. Store UUID resolution
  let store = existingProduct.store;
  if (typeof store === "object" && store) {
    store = store._id || store.id;
  }
  if (req.body.store !== undefined) {
    if (req.body.store === null || req.body.store === "") {
      store = null;
    } else if (
      typeof req.body.store === "object" &&
      (req.body.store._id || req.body.store.id)
    ) {
      store = req.body.store._id || req.body.store.id;
    } else if (typeof req.body.store === "string" && req.body.store.trim()) {
      store = req.body.store.trim();
    }
  }

  // 9. Images (preserve existing if none or empty provided)
  let images = existingProduct.images || [];
  if (req.body.images !== undefined) {
    const normalized = normalizeImages(req.body);
    if (Array.isArray(normalized) && normalized.length > 0) {
      images = normalized;
    }
  }

  // 10. Approval & Status
  const product_approved = normalizeApprovalStatus(
    req.body.ProductApproved ||
      req.body.productApproved ||
      existingProduct.productApproved ||
      existingProduct.product_approved ||
      "approved"
  );
  const rejection_reason =
    req.body.rejectionReason !== undefined
      ? parseMaybeJson(req.body.rejectionReason)
      : existingProduct.rejectionReason || existingProduct.rejection_reason;

  const updatePayload = {
    title,
    slug,
    description,
    price,
    old_price,
    category,
    subcategory,
    brand: effectiveBrand,
    quantity,
    postedbyuserid,
    store,
    product_approved,
    rejection_reason,
    images,
    unit: effectiveUnit,
    attributes: mergedAttributes,
  };

  try {
    const updatedProduct = await productRepository.updateById(req.params.id, updatePayload);
    clearCache("product");
    clearCache("MerchantdashBoard");
    createActivity({
      action: "Update Product",
      resource: "Product",
      resourceId: updatedProduct._id || updatedProduct.id,
      user: req.user?._id || req.user?.id || postedbyuserid,
      details: {
        title: updatedProduct.title,
        price: updatedProduct.price,
        category: updatedProduct.category,
      },
    }).catch((err) => console.error("Activity log error:", err.message));

    return res.json(updatedProduct);
  } catch (error) {
    console.error("Failed to update product:", error);
    return res.status(400).json({
      status: "fail",
      message: error.message || "Failed to update product in database",
      error: error.message,
    });
  }
});

const deleteProduct = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  
  const product = await productRepository.findById(req.params.id);
  if (!product) {
    return res.status(404).json({ message: "Product not found" });
  }
  
  const deletedProduct = await productRepository.deleteById(req.params.id);
  clearCache("product");
  clearCache("MerchantdashBoard");
  createActivity({
    action: "Delete Product",
    resource: "Product",
    resourceId: req.params.id,
    user: req.user?._id || req.user?.id,
    details: { title: product.title },
  }).catch((err) => console.error("Activity log error:", err.message));
  res.json({ message: "Product successfully deleted", deletedProduct });
});

const getaProduct = asyncHandler(async (req, res) => {
  const { id } = req.params;
  if (id === "search") {
    return searchProducts(req, res);
  }
  if (id === "suggestions") {
    return searchSuggestions(req, res);
  }
  if (id === "filters") {
    return getSearchFilters(req, res);
  }

  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  if (!uuidRegex.test(id)) {
    return res.status(404).json({ message: "Invalid product ID format" });
  }

  const product = await productRepository.findById(id);
  if (!product) return res.status(404).json({ message: "Product not found" });
  res.json(product);
});

const buildProductFilters = (query = {}, fallbackApproval = null) => {
  const filters = {};
  ["category", "subcategory", "store"].forEach((key) => {
    if (query[key] !== undefined) filters[key] = query[key];
  });
  if (query.PostedByuserId) filters.postedbyuserid = query.PostedByuserId;
  if (fallbackApproval) filters.product_approved = fallbackApproval;
  if (query.ProductApproved) filters.product_approved = query.ProductApproved;
  return filters;
};

const getAllProduct = asyncHandler(async (req, res) => {
  // If search query is provided to /api/product, delegate to searchProducts
  if (req.query.q || req.query.search || req.query.keyword) {
    req.query.q = req.query.q || req.query.search || req.query.keyword;
    return searchProducts(req, res);
  }

  const page = Number(req.query.page || 1);
  const limit = Number(req.query.limit || 0);
  const products = await productRepository.findAll({
    filters: buildProductFilters(req.query, "approved"),
    limit: limit || undefined,
    offset: limit ? (page - 1) * limit : 0,
  });
  res.json(products);
});

const NotApprovedProducts = asyncHandler(async (req, res) => {
  const page = Number(req.query.page || 1);
  const limit = Number(req.query.limit || 10);
  const products = await productRepository.findAll({
    filters: buildProductFilters(req.query, "pending"),
    limit,
    offset: (page - 1) * limit,
  });
  const totalCount = await productRepository.count({ product_approved: "pending" });
  res.status(200).json({
    products,
    pagination: { currentPage: page, totalPages: Math.ceil(totalCount / limit), totalCount },
  });
});

const RejectedProducts = asyncHandler(async (req, res) => {
  const page = Number(req.query.page || 1);
  const limit = Number(req.query.limit || 10);
  const products = await productRepository.findAll({
    filters: buildProductFilters(req.query, "rejected"),
    limit,
    offset: (page - 1) * limit,
  });
  const totalCount = await productRepository.count({ product_approved: "rejected" });
  res.status(200).json({
    products,
    pagination: { currentPage: page, totalPages: Math.ceil(totalCount / limit), totalCount },
  });
});

const addToWishlist = asyncHandler(async (req, res) => {
  const user = await userRepository.findById(req.user._id);
  const wishlist = Array.isArray(user.wishlist) ? [...user.wishlist] : [];
  const alreadyAdded = wishlist.includes(req.body.productId);
  const updatedUser = await userRepository.updateById(req.user._id, {
    wishlist: alreadyAdded ? wishlist.filter((id) => id !== req.body.productId) : [...wishlist, req.body.productId],
  });
  res.json(updatedUser);
});

const rating = asyncHandler(async (req, res) => {
  const product = await productRepository.findById(req.body.prodId);
  if (!product) return res.status(404).json({ message: "Product not found" });

  const ratings = Array.isArray(product.ratings) ? [...product.ratings] : [];
  const index = ratings.findIndex((item) => item.postedby === req.user._id);
  if (index >= 0) ratings[index] = { ...ratings[index], star: req.body.star, comment: req.body.comment };
  else ratings.push({ star: req.body.star, comment: req.body.comment, postedby: req.user._id });

  const total = ratings.length;
  const average = total ? Math.round(ratings.reduce((sum, item) => sum + Number(item.star || 0), 0) / total) : 0;
  res.json(await productRepository.updateById(req.body.prodId, { ratings, totalrating: average }));
});

const getStoreProducts = asyncHandler(async (req, res) => {
  const products = await productRepository.findByStore(req.params.id);
  if (!products.length) return res.status(202).json({ message: "No products found for this store" });
  res.status(200).json(products);
});

const updateProductStatus = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  if (!req.body.status) return res.status(400).json({ message: "Status is required" });
  const updatedProduct = await productRepository.updateById(req.params.id, {
    product_approved: normalizeApprovalStatus(req.body.status),
  });
  clearCache("product");
  clearCache("MerchantdashBoard");
  await createActivity({
    action: "Update Product status",
    resource: "Product",
    resourceId: updatedProduct._id,
    user: updatedProduct.PostedByuserId,
    details: { updatedProduct },
  });
  res.json(updatedProduct);
});

const buildCategoryCounts = (products) => {
  const counts = products.reduce((acc, product) => {
    acc[product.category] = (acc[product.category] || 0) + 1;
    return acc;
  }, {});
  return Object.entries(counts).map(([category, count]) => ({ category, count }));
};

const getProductCountByCategory = async (req, res) => {
  try {
    const merchantId = req.params.id || req.params.merchantId;
    const counts = await productRepository.countByCategoryForMerchant(merchantId);
    res.status(200).json({
      success: true,
      message: "Product count by unique category retrieved successfully",
      data: counts,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: "Server Error", error: error.message });
  }
};

const fetchRecentProducts = async (req, res) => {
  try {
    const recentProducts = await productRepository.findByMerchant(req.params.id, { limit: 10 });
    if (!recentProducts.length) return res.status(200).json({ data: [] });
    res.status(200).json({ data: recentProducts });
  } catch (error) {
    res.status(500).json({ message: "Server error, please try again later." });
  }
};

const EachMerchantProducts = async (req, res) => {
  try {
    const recentProducts = await productRepository.findByMerchant(req.params.id);
    if (!recentProducts.length) return res.status(200).json({ data: [] });
    res.status(200).json({ data: recentProducts });
  } catch (error) {
    res.status(500).json({ message: "Server error, please try again later." });
  }
};

const AllGetProductCountByCategory = async (req, res) => {
  try {
    const counts = await productRepository.countByCategory();
    res.status(200).json({
      success: true,
      message: "Product count by unique category retrieved successfully",
      data: counts,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: "Server Error", error: error.message });
  }
};

const AllfetchRecentProducts = async (req, res) => {
  try {
    const recentProducts = await productRepository.findAll({ limit: 10 });
    if (!recentProducts.length) return res.status(202).json({ message: "No products found" });
    res.status(200).json({ data: recentProducts });
  } catch (error) {
    res.status(500).json({ message: "Server error, please try again later." });
  }
};

const AllEachMerchantProducts = async (req, res) => {
  try {
    const recentProducts = await productRepository.findAll();
    if (!recentProducts.length) return res.status(200).json({ message: "No products found for this merchant." });
    res.status(200).json({ data: recentProducts });
  } catch (error) {
    res.status(500).json({ message: "Server error, please try again later." });
  }
};

const getProductStats = async (req, res) => {
  try {
    const stats = await productRepository.getProductStats();
    res.status(200).json({ success: true, stats });
  } catch (error) {
    res.status(500).json({ success: false, message: "Server error", error: error.message });
  }
};

const searchProducts = asyncHandler(async (req, res) => {
  try {
    const results = await productRepository.searchProducts(req.query);
    res.status(200).json({
      success: true,
      ...results,
    });
  } catch (error) {
    console.error("searchProducts error:", error);
    res.status(500).json({
      success: false,
      message: "Failed to perform product search",
      error: error.message,
    });
  }
});

const searchSuggestions = asyncHandler(async (req, res) => {
  try {
    const { q, limit } = req.query;
    const results = await productRepository.getSearchSuggestions(q, limit ? parseInt(limit, 10) : 8);
    res.status(200).json({
      success: true,
      ...results,
    });
  } catch (error) {
    console.error("searchSuggestions error:", error);
    res.status(500).json({
      success: false,
      message: "Failed to retrieve search suggestions",
      error: error.message,
    });
  }
});

const getSearchFilters = asyncHandler(async (req, res) => {
  try {
    const { category } = req.query;
    const filters = await productRepository.getSearchFilterOptions(category);
    res.status(200).json({
      success: true,
      filters,
    });
  } catch (error) {
    console.error("getSearchFilters error:", error);
    res.status(500).json({
      success: false,
      message: "Failed to retrieve search filters",
      error: error.message,
    });
  }
});

module.exports = {
  createProduct,
  getaProduct,
  getAllProduct,
  updateProduct,
  deleteProduct,
  addToWishlist,
  rating,
  updateProductStatus,
  getStoreProducts,
  getProductCountByCategory,
  fetchRecentProducts,
  EachMerchantProducts,
  AllGetProductCountByCategory,
  AllfetchRecentProducts,
  AllEachMerchantProducts,
  NotApprovedProducts,
  RejectedProducts,
  getProductStats,
  searchProducts,
  searchSuggestions,
  getSearchFilters,
};
