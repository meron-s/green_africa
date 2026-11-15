const express = require("express");
const path = require("path");
const fs = require("fs");
const multer = require("multer");
const user_controller = require("../controllers/uploadController");
const router = express.Router();

const uploadDir = path.join(__dirname, "..", "uploads");
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: function (req, file, callback) {
    callback(null, uploadDir);
  },
  filename: function (req, file, callback) {
    const ext = path.extname(file.originalname) || ".jpg";
    const safeBase = path.basename(file.originalname, ext).replace(/[^a-zA-Z0-9_-]/g, "_");
    callback(null, `${safeBase}_${Date.now()}_${Math.round(Math.random() * 1e6)}${ext}`);
  },
});

const maxSize = 15 * 1024 * 1024; // 15 MB
const upload = multer({
  storage: storage,
  limits: { fileSize: maxSize },
});

router.post("/create", upload.array("multiple_image", 10), user_controller.create);
router.delete("/delete-img/:id", user_controller.deleteImage);

module.exports = router;
