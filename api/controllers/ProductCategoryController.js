const asyncHandler = require("express-async-handler");
const validateMongoDbId = require("../utils/validateMongoDbId");
const { productCategoryRepository } = require("../repositories/catalogRepositories");
const { createActivity } = require("../services/activityService");
const { extractImageUrl } = require("../utils/imageUrl");
const db = require("../configure/wubFashionDB");

const readCategoryImageFromBody = (body = {}) =>
  extractImageUrl(
    body.image ?? body.Image ?? body.imageUrl ?? body.image_url ?? body.secure_url
  );

const bodyHasImageField = (body = {}) =>
  [body.image, body.Image, body.imageUrl, body.image_url, body.secure_url].some(
    (value) => value !== undefined
  );

/** Persist image with direct SQL so saves work even if repository allowedFields is stale on server. */
const saveCategoryImage = async (categoryId, imageSource) => {
  if (!categoryId) {
    return null;
  }

  const normalized =
    typeof imageSource === "object" && imageSource !== null
      ? readCategoryImageFromBody(imageSource)
      : extractImageUrl(imageSource);
  await db.query(
    `UPDATE product_categories SET image = $1, updated_at = NOW() WHERE id = $2`,
    [normalized, categoryId]
  );

  return productCategoryRepository.findById(categoryId);
};

const createCategory = asyncHandler(async (req, res) => {
  const image = readCategoryImageFromBody(req.body);
  const payload = {
    title: req.body.title,
    postedbyuserid: req.body.PostedByuserId || req.user?._id || req.user?.id,
  };
  if (image) {
    payload.image = image;
  }

  let newCategory = await productCategoryRepository.create(payload);
  if (bodyHasImageField(req.body)) {
    newCategory = await saveCategoryImage(newCategory._id || newCategory.id, req.body);
  }

  await createActivity({
    action: "Create Category",
    resource: "Category",
    resourceId: newCategory._id || newCategory.id,
    user: newCategory.PostedByuserId || req.user?._id || req.user?.id,
    details: { createdCategory: req.body },
  }).catch((err) => {
    console.error("[createCategory] activity log failed:", err.message);
  });
  res.json(newCategory);
});

const updateCategory = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  const payload = {};
  if (req.body.title !== undefined) payload.title = req.body.title;
  if (bodyHasImageField(req.body)) {
    payload.image = readCategoryImageFromBody(req.body);
  }
  if (req.body.PostedByuserId !== undefined) {
    payload.postedbyuserid = req.body.PostedByuserId;
  } else if (req.user?._id || req.user?.id) {
    payload.postedbyuserid = req.user?._id || req.user?.id;
  }

  let updatedCategory = await productCategoryRepository.updateById(req.params.id, payload);
  if (bodyHasImageField(req.body)) {
    updatedCategory = await saveCategoryImage(req.params.id, req.body);
  }

  await createActivity({
    action: "Update Category",
    resource: "Category",
    resourceId: updatedCategory._id || updatedCategory.id,
    user: updatedCategory.PostedByuserId || req.user?._id || req.user?.id,
    details: { updatedCategory: req.body },
  }).catch((err) => {
    console.error("[updateCategory] activity log failed:", err.message);
  });
  res.json(updatedCategory);
});

const deleteCategory = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  const deletedCategory = await productCategoryRepository.deleteById(req.params.id);
  await createActivity({
    action: "Delete Category",
    resource: "Category",
    resourceId: deletedCategory?._id,
    user: deletedCategory?.PostedByuserId,
    details: { deletedCategory: req.body },
  });
  res.json(deletedCategory);
});

const getCategory = asyncHandler(async (req, res) => {
  validateMongoDbId(req.params.id);
  res.json(await productCategoryRepository.findById(req.params.id));
});

const getallCategory = asyncHandler(async (req, res) => res.json(await productCategoryRepository.findAll()));

module.exports = { createCategory, updateCategory, deleteCategory, getCategory, getallCategory };
