const fs = require("fs");
const path = require("path");
const { upload, deleteImage } = require("../utils/cloudinary");
const vm = require("v-response");

exports.create = async (req, res, next) => {
    if (!req.files || req.files.length === 0) {
        return res.status(400).json(vm.ApiResponse(false, 400, "No file uploaded"));
    }

    const files = req.files;
    try {
        const uploadPromises = files.map(async (file) => {
            const filePath = file.path;
            try {
                // Primary storage: Cloudinary
                const uploadResult = await upload(filePath);
                try {
                    if (fs.existsSync(filePath)) fs.unlinkSync(filePath);
                } catch (_) {}
                return {
                    public_id: uploadResult.public_id,
                    secure_url: uploadResult.secure_url,
                    url: uploadResult.secure_url,
                };
            } catch (cloudErr) {
                console.warn(
                    "Cloudinary upload failed, falling back to local static storage:",
                    cloudErr.message || cloudErr
                );
                // Fallback: Copy to static images directory
                const filename = path.basename(filePath);
                const staticImagesDir = path.join(__dirname, "..", "upload", "images");
                if (!fs.existsSync(staticImagesDir)) {
                    fs.mkdirSync(staticImagesDir, { recursive: true });
                }
                const destPath = path.join(staticImagesDir, filename);
                if (filePath !== destPath) {
                    fs.copyFileSync(filePath, destPath);
                    try {
                        if (fs.existsSync(filePath)) fs.unlinkSync(filePath);
                    } catch (_) {}
                }
                const port = process.env.PORT || 4000;
                const baseUrl = (process.env.BASE_URL || `http://localhost:${port}`).replace(/\/+$/, "");
                const localUrl = `${baseUrl}/images/${filename}`;
                return {
                    public_id: `local_${Date.now()}_${filename}`,
                    secure_url: localUrl,
                    url: localUrl,
                };
            }
        });

        const images = await Promise.all(uploadPromises);
        return res.json(images);
    } catch (e) {
        console.error("Upload handler error:", e);
        return next(e);
    }
};

exports.deleteImage = async (req, res, next) => {
    const { id } = req.params;
    try {
        if (id && id.startsWith("local_")) {
            const filename = id.split("_").slice(2).join("_");
            const localFile = path.join(__dirname, "..", "upload", "images", filename);
            if (fs.existsSync(localFile)) {
                try { fs.unlinkSync(localFile); } catch (_) {}
            }
            return res.status(200).json(vm.ApiResponse(true, 200, "Image deleted successfully"));
        }

        const result = await deleteImage(id);
        if (result.result === "ok" || result.result === "not found") {
            return res.status(200).json(vm.ApiResponse(true, 200, "Image deleted successfully"));
        } else {
            return res.status(400).json(vm.ApiResponse(false, 400, "Failed to delete image", result));
        }
    } catch (e) {
        console.log("Error deleting image:", e);
        return res.status(500).json(vm.ApiResponse(false, 500, "Server error", e));
    }
};
