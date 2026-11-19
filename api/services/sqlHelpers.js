const { extractImageUrl } = require("../utils/imageUrl");

const toCamel = (value) =>
  value.replace(/_([a-z])/g, (_, char) => char.toUpperCase());

const serializeRow = (row) => {
  if (!row) {
    return null;
  }

  const serialized = {};

  for (const [key, value] of Object.entries(row)) {
    const camelKey = toCamel(key);
    if (value instanceof Date) {
      serialized[camelKey] = value.toISOString();
    } else if (
      typeof value === "string" &&
      (camelKey.endsWith("At") || camelKey === "createdAt" || camelKey === "updatedAt") &&
      value.trim().length > 0 &&
      !value.endsWith("Z") &&
      !value.includes("+") &&
      !/-\d\d:?\d\d$/.test(value)
    ) {
      const iso = value.trim().replace(" ", "T");
      serialized[camelKey] = `${iso}Z`;
    } else {
      serialized[camelKey] = value;
    }
  }

  if (row.id && !serialized._id) {
    serialized._id = row.id;
  }

  if (serialized.postedbyuserid && !serialized.PostedByuserId) {
    serialized.PostedByuserId = serialized.postedbyuserid;
  }

  let pic = serialized.profilePicture || serialized.profile_picture || serialized.ProfilePicture;
  if (typeof pic === "string" && (pic.startsWith("[") || pic.startsWith("{"))) {
    try {
      pic = JSON.parse(pic);
    } catch (_) {}
  }
  if (pic) {
    if (!Array.isArray(pic) && typeof pic === "object") {
      pic = [pic];
    } else if (typeof pic === "string" && pic.trim().length > 0) {
      pic = [{ secure_url: pic.trim(), url: pic.trim() }];
    }
    serialized.profilePicture = pic;
    serialized.ProfilePicture = pic;
  }

  if (serialized.tinNumber && !serialized.TinNumber) {
    serialized.TinNumber = serialized.tinNumber;
  }

  if (serialized.isread !== undefined && serialized.Isread === undefined) {
    serialized.Isread = serialized.isread;
  }

  if (serialized.productApproved && serialized.ProductApproved === undefined) {
    serialized.ProductApproved = serialized.productApproved;
  }

  if (typeof serialized.attributes === "string") {
    try {
      serialized.attributes = JSON.parse(serialized.attributes);
    } catch (_) {}
  }
  if (!serialized.attributes || typeof serialized.attributes !== "object" || Array.isArray(serialized.attributes)) {
    serialized.attributes = {};
  }

  if (serialized.postalCode !== undefined && serialized.postalCode !== null) {
    serialized.postalCode = Number(serialized.postalCode);
  }

  if (serialized.price !== undefined && serialized.price !== null) {
    serialized.price = Number(serialized.price);
  }

  if (serialized.oldPrice !== undefined && serialized.oldPrice !== null) {
    serialized.oldPrice = Number(serialized.oldPrice);
  }

  if (serialized.totalPrice !== undefined && serialized.totalPrice !== null) {
    serialized.totalPrice = Number(serialized.totalPrice);
  }

  if (
    serialized.totalPriceAfterDiscount !== undefined &&
    serialized.totalPriceAfterDiscount !== null
  ) {
    serialized.totalPriceAfterDiscount = Number(serialized.totalPriceAfterDiscount);
  }

  if (serialized.amount !== undefined && serialized.amount !== null) {
    serialized.amount = Number(serialized.amount);
  }

  if (serialized.discount !== undefined && serialized.discount !== null) {
    serialized.discount = Number(serialized.discount);
  }

  if (
    serialized.minOrderAmount !== undefined &&
    serialized.minOrderAmount !== null
  ) {
    serialized.minOrderAmount = Number(serialized.minOrderAmount);
  }

  if (
    serialized.maxDiscountAmount !== undefined &&
    serialized.maxDiscountAmount !== null
  ) {
    serialized.maxDiscountAmount = Number(serialized.maxDiscountAmount);
  }

  if (serialized.totalrating !== undefined && serialized.totalRating === undefined) {
    serialized.totalRating = Number(serialized.totalrating);
  }

  if (serialized.image !== undefined && serialized.image !== null) {
    serialized.image = extractImageUrl(serialized.image);
  }

  return serialized;
};

const serializeRows = (rows = []) => rows.map(serializeRow);

module.exports = {
  serializeRow,
  serializeRows,
};
