const parseMaybeJson = (value) => {
  if (typeof value !== "string") {
    return value;
  }

  const trimmed = value.trim();
  if (!trimmed) {
    return value;
  }

  if (!trimmed.startsWith("{") && !trimmed.startsWith("[")) {
    return value;
  }

  try {
    return JSON.parse(trimmed);
  } catch (error) {
    return value;
  }
};

/**
 * Normalize any stored/uploaded image value to a single HTTPS URL string (or null).
 */
const extractImageUrl = (raw) => {
  if (raw === undefined || raw === null) {
    return null;
  }

  if (Array.isArray(raw)) {
    if (!raw.length) {
      return null;
    }
    return extractImageUrl(raw[0]);
  }

  if (typeof raw === "object") {
    const candidate =
      raw.secure_url ||
      raw.secureUrl ||
      raw.url ||
      raw.image ||
      raw.imageUrl ||
      raw.path ||
      raw.image_url;
    if (candidate !== undefined && candidate !== null) {
      return extractImageUrl(candidate);
    }
    return null;
  }

  if (typeof raw === "string") {
    const trimmed = raw.trim();
    if (!trimmed) {
      return null;
    }

    if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) {
      return trimmed;
    }

    const parsed = parseMaybeJson(trimmed);
    if (parsed !== trimmed) {
      return extractImageUrl(parsed);
    }

    const match = trimmed.match(/https?:\/\/[^\s,"'}]+/i);
    if (match) {
      return match[0];
    }
  }

  return null;
};

module.exports = {
  extractImageUrl,
  parseMaybeJson,
};
