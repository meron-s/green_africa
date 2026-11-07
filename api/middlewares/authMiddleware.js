const jwt = require("jsonwebtoken");
const asyncHandler = require("express-async-handler");
const userRepository = require("../repositories/userRepository");

const authMiddleware = asyncHandler(async (req, res, next) => {
  let token;

  if (req?.headers?.authorization?.startsWith("Bearer")) {
    token = req.headers.authorization.split(" ")[1];
  }

  if (!token) {
    return res.status(401).json({ message: "No token provided in header." });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await userRepository.findById(decoded?.userId);

    if (!user) {
      return res.status(404).json({ message: "User not found. Please login again." });
    }

    req.user = { ...user, id: user._id };
    next();
  } catch (error) {
    console.error("JWT Verification Error:", error.message);
    return res
      .status(401)
      .json({ message: "Not Authorized, token expired. Please login again." });
  }
});

const requireRole = (...roles) =>
  asyncHandler(async (req, res, next) => {
    const userRole = (req.user?.role || "").toLowerCase();
    const normalizedRoles = roles.map((r) => r.toLowerCase());

    // SuperAdmin naturally has access to all admin routes
    if (userRole === "superadmin" || normalizedRoles.includes(userRole)) {
      return next();
    }

    return res.status(403).json({ message: "Access denied." });
  });

module.exports = {
  authMiddleware,
  isSuperAdmin: requireRole("superAdmin"),
  isAdmin: requireRole("admin", "superAdmin"),
  isMerchant: requireRole("merchant"),
  isSuperAdminOrAdmin: requireRole("superAdmin", "admin"),
  isSuperAdminOrMerchant: requireRole("superAdmin", "merchant"),
  isAdminSuperAdminOrMerchant: requireRole("superAdmin", "merchant", "admin"),
};
