const express = require("express");
const {
    createStore,     
    updateStore,   
    deleteStore,     
    getStore,        
    getallStore,     
    getStoresByUser,
} = require("../controllers/StoreController");

const { authMiddleware, isAdmin } = require("../middlewares/authMiddleware");

const router = express.Router();
router.post("/", authMiddleware, isAdmin, createStore);
router.get("/storeList/:id", getStoresByUser);
router.get("/", getallStore);
router.get("/:id", getStore);
router.put("/:id", authMiddleware, isAdmin, updateStore);
router.delete("/:id", authMiddleware, isAdmin, deleteStore);

module.exports = router;
