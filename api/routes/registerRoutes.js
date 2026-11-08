const express = require("express");
const { authMiddleware, isSuperAdmin } = require("../middlewares/authMiddleware");
const { registerUser } = require("../controllers/registerController");  

const router = express.Router();

router.post("/register", authMiddleware, isSuperAdmin, registerUser);  

module.exports = router;
