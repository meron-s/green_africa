const cloudinary = require("../configure/cloudinary");

function upload(file) {
    return new Promise((resolve, reject) => {
        cloudinary.uploader.upload(
            file,
            {
                resource_type: "auto",
                transformation: [
                    { width: 1200, height: 1200, crop: "limit" },
                    { quality: "auto:good" },
                    { fetch_format: "auto" },
                ],
            },
            (err, res) => {
                if (err) {
                    console.log("cloudinary err:", err);
                    reject(err);
                } else {
                    resolve({
                        public_id: res.public_id,
                        secure_url: res.secure_url,
                    });
                }
            }
        );
    });
}

function deleteImage(publicId) {
    if (!publicId) {
        return Promise.resolve({ result: "not found" });
    }

    const { cloud_name, api_key, api_secret } = cloudinary.config();
    if (!cloud_name || !api_key || !api_secret) {
        console.log("cloudinary delete skipped: missing credentials");
        return Promise.resolve({ result: "not found" });
    }

    return new Promise((resolve) => {
        cloudinary.uploader.destroy(publicId, (err, result) => {
            if (err) {
                console.log("cloudinary delete err:", err);
                resolve({ result: "not found" });
                return;
            }
            console.log("cloudinary delete res:", result);
            resolve(result || { result: "not found" });
        });
    });
}

module.exports = upload;
module.exports.upload = upload;
module.exports.deleteImage = deleteImage;
