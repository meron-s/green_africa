/**
 * Normalize category/product image values from API or upload responses.
 */
export const extractImageUrl = (raw) => {
  if (raw === undefined || raw === null) {
    return "";
  }

  if (Array.isArray(raw)) {
    if (!raw.length) return "";
    return extractImageUrl(raw[0]);
  }

  if (typeof raw === "object") {
    const candidate =
      raw.secure_url ||
      raw.secureUrl ||
      raw.url ||
      raw.image ||
      raw.imageUrl;
    if (candidate !== undefined && candidate !== null) {
      return extractImageUrl(candidate);
    }
    return "";
  }

  if (typeof raw === "string") {
    const trimmed = raw.trim();
    if (!trimmed) return "";
    if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) {
      return trimmed;
    }
    if (trimmed.startsWith("{") || trimmed.startsWith("[")) {
      try {
        return extractImageUrl(JSON.parse(trimmed));
      } catch {
        const match = trimmed.match(/https?:\/\/[^\s,"'}]+/i);
        return match ? match[0] : "";
      }
    }
  }

  return "";
};

/** Extract first uploaded image URL from upload API response shapes. */
export const extractUploadResponseUrl = (payload) => {
  if (!payload) return "";

  const list = Array.isArray(payload)
    ? payload
    : Array.isArray(payload.data)
      ? payload.data
      : Array.isArray(payload.payload)
        ? payload.payload
        : null;

  if (list && list.length) {
    return extractImageUrl(list[0]);
  }

  return extractImageUrl(payload);
};

/** True when value normalizes to an http(s) URL (Cloudinary, CDN, direct image links). */
export const isHttpImageUrl = (value) => {
  const url = extractImageUrl(value);
  return Boolean(url && /^https?:\/\//i.test(url));
};

/** Normalize upload/link value to API product image shape. */
export const toProductImageRecord = (input) => {
  if (!input) return null;

  if (typeof input === "object") {
    const url = extractImageUrl(input.secure_url || input.url || input.image || input);
    if (!isHttpImageUrl(url)) return null;
    const publicId =
      input.public_id && String(input.public_id).trim()
        ? String(input.public_id).trim()
        : `link_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;
    return { public_id: publicId, secure_url: url, url };
  }

  const url = extractImageUrl(input);
  if (!isHttpImageUrl(url)) return null;
  return {
    public_id: `link_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`,
    secure_url: url,
    url,
  };
};

export const getProductImagePreviewUrl = (img) =>
  extractImageUrl(img?.secure_url || img?.url || img);

export const isCloudinaryPublicId = (publicId) =>
  Boolean(publicId && !String(publicId).startsWith("link_"));
