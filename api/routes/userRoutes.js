const express = require("express");
const {
  createUser,
  createAppUser,
  verifyEmail,
  forgotPassword,
  verifyOTP,
  resetPassword,
  requestPinChangeOTP,
  changePin,
  loginUserCtrl,
  googleLoginCtrl,
  getallUser,
  getaUser,
  deleteaUser,
  updatedUser,
  blockUser,
  unblockUser,
  handleRefreshToken,
  logout,
  updatePassword,
  getWishlist,
  addToWishlist,
  removeFromWishlist,
  saveAddress,
  userCart,
  getUserCart,
  removeProductFromCart,
  updateProductQuantityFromCart,
  getMyOrders,
  emptyCart,
  getMonthWiseOrderIncome,
  getMonthWiseOrderCount,
  getYearlyTotalOrder,
  getAllOrders,
  getsingleOrder,
  updateOrder,
  getDeliveryBoys,
  assignOrderToDeliveryBoy,
  updateDeliveryBoy,
  deleteDeliveryBoy,
  changePassword,
  getUsersByRole,
  getUserCount,
  updateUserStatus,
  createAdminUser,
} = require("../controllers/userController");
const { authMiddleware, isAdmin, isSuperAdmin, isSuperAdminOrAdmin, isAdminSuperAdminOrMerchant } = require("../middlewares/authMiddleware");
const { cacheMiddleware } = require("../middlewares/cacheMiddleware");
//const { checkout, paymentVerification } = require("../controller/paymentCtrl");
const router = express.Router();

router.get("/getallorders", cacheMiddleware(60), getAllOrders);
router.get("/all-users", cacheMiddleware(120), getallUser);
router.get("/getmyorders", authMiddleware, getMyOrders);

router.get("/getMonthWiseOrderIncome", cacheMiddleware(300), getMonthWiseOrderIncome);
router.get("/getyearlyorders", cacheMiddleware(300), getYearlyTotalOrder);

router.put('/changepassword/:token', changePassword);
router.get("/userList", cacheMiddleware(180), getUsersByRole);
router.get("/userCounts", cacheMiddleware(180), getUserCount);

router.post("/register", createUser);
router.post("/appRegister", createAppUser);
router.post("/admin", authMiddleware, isSuperAdmin, createAdminUser);
router.post("/verify-email", verifyEmail);

router.put("/ForgotPassword", forgotPassword);
router.post("/ForgotPassword", forgotPassword);
router.post("/forgot-password", forgotPassword);
router.put("/forgot-password", forgotPassword);
router.post("/verify-otp", verifyOTP);
router.post("/reset-password", resetPassword);
router.post("/request-pin-change-otp", authMiddleware, requestPinChangeOTP);
router.put("/change-pin", authMiddleware, changePin);
router.put("/password", authMiddleware, updatePassword);
router.put("/change-password", authMiddleware, updatePassword);
router.post("/login", loginUserCtrl);
router.post("/google-login", googleLoginCtrl);
router.post("/cart", authMiddleware, userCart);
router.post("/wishlist", authMiddleware, addToWishlist);



router.get("/getaOrder/:id", authMiddleware, isAdminSuperAdminOrMerchant, getsingleOrder);
router.put("/updateOrder/:id", authMiddleware, isSuperAdminOrAdmin, updateOrder);

router.get("/refresh", handleRefreshToken);
router.get("/logout", logout);
router.get("/wishlist", authMiddleware, getWishlist);
router.get("/cart", authMiddleware, getUserCart);



router.delete(
  "/delete-product-cart/:cartItemId",
  authMiddleware,
  removeProductFromCart
);
router.delete(
  "/update-product-cart/:cartItemId/:newQuantity",
  authMiddleware,
  updateProductQuantityFromCart
);

router.delete("/remove-wishlist/:id", authMiddleware, removeFromWishlist); // protect middleware is used for authentication

router.delete("/empty-cart", authMiddleware, emptyCart);

router.put("/:role/:id/status", authMiddleware, isSuperAdmin, updateUserStatus);
router.put("/:id/status", authMiddleware, isSuperAdmin, updateUserStatus);
router.delete("/:role/:id", authMiddleware, isSuperAdmin, deleteaUser);
router.delete("/:id", authMiddleware, isSuperAdmin, deleteaUser);

router.put("/edit-user", authMiddleware, updatedUser);
router.put("/save-address", authMiddleware, saveAddress);
router.put("/block-user/:id", authMiddleware, isSuperAdmin, blockUser);
router.put("/unblock-user/:id", authMiddleware, isSuperAdmin, unblockUser);

router.get("/:id", cacheMiddleware(120), getaUser);
router.put("/:id", authMiddleware, updatedUser);

module.exports = router;
