function parseClientUrls(raw = process.env.CLIENT_URLS) {
  return String(raw || "")
    .split(/[\s,]+/)
    .map((url) => url.trim().replace(/\/+$/, ""))
    .filter(Boolean);
}

function normalizeOrigin(origin) {
  return String(origin || "").trim().replace(/\/+$/, "");
}

const allowedOrigins = parseClientUrls();

function isNativeAppOrigin(origin) {
  if (!origin) return true;

  const normalized = normalizeOrigin(origin).toLowerCase();
  if (!normalized || normalized === "null") return true;
  if (normalized.startsWith("file:")) return true;

  // Allow any localhost or 127.0.0.1 on any port (Flutter Web, React dev server, etc.)
  if (/^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/i.test(normalized)) return true;

  return false;
}

function isAllowedOrigin(origin) {
  if (isNativeAppOrigin(origin)) return true;
  const normalized = normalizeOrigin(origin);
  if (allowedOrigins.includes(normalized)) return true;
  // Automatically permit all Vercel production, branch, and preview deployments
  if (/^https:\/\/[a-z0-9\-_.]+\.vercel\.app$/i.test(normalized)) return true;
  return false;
}

function corsOrigin(origin, callback) {
  if (isAllowedOrigin(origin)) {
    callback(null, true);
    return;
  }
  callback(null, false);
}

const corsOptions = {
  origin: corsOrigin,
  credentials: true,
  methods: ["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"],
  allowedHeaders: [
    "Content-Type",
    "Authorization",
    "Accept",
    "User-Agent",
    "X-Requested-With",
    "Origin",
    "Cache-Control",
    "Pragma",
  ],
};

module.exports = {
  allowedOrigins,
  corsOptions,
  corsOrigin,
  isAllowedOrigin,
};
