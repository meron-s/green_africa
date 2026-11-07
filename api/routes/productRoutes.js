const express = require("express");
const {
    createProduct,
    getaProduct,
    getAllProduct,
    updateProduct,
    deleteProduct,
    addToWishlist,
    rating,
    //new 
    getStoreProducts,
    getProductCountByCategory,
    fetchRecentProducts,
    EachMerchantProducts,
    AllGetProductCountByCategory,
    AllfetchRecentProducts,
    NotApprovedProducts,
    RejectedProducts,
    AllMerchantProducts,
    getProductStats,
} = require("../controllers/productController");
const { isAdmin, authMiddleware, isAdminSuperAdminOrMerchant } = require("../middlewares/authMiddleware");
const { cacheMiddleware } = require("../middlewares/cacheMiddleware");

const router = express.Router();


//new - with caching for performance
router.get("/admin/stats", cacheMiddleware(60), getProductStats);
router.get("/MerchantdashBoard", cacheMiddleware(300), AllGetProductCountByCategory);
router.get("/MerchantdashBoard/:id", cacheMiddleware(300), getProductCountByCategory)
router.get('/recent', cacheMiddleware(180), AllfetchRecentProducts);
router.get('/recent/:id', cacheMiddleware(180), fetchRecentProducts);
router.get('/AllProduct/:id', cacheMiddleware(120), EachMerchantProducts);
router.get("/store/:id", cacheMiddleware(180), getStoreProducts);
router.get('/NotApproved', cacheMiddleware(60), NotApprovedProducts);
router.get('/Rejected', cacheMiddleware(60), RejectedProducts);



router.post("/", createProduct);

router.get("/:id", cacheMiddleware(300), getaProduct);

router.put("/wishlist", authMiddleware, addToWishlist);
router.put("/rating", authMiddleware, rating);

router.put("/:id", updateProduct);
router.delete("/:id", authMiddleware, isAdminSuperAdminOrMerchant, deleteProduct);

router.get("/", cacheMiddleware(180), getAllProduct);



module.exports = router;