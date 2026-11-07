import React, { useState } from "react";
import Dropzone from "react-dropzone";
import { useDispatch } from "react-redux";
import { toast } from "react-toastify";
import {
  AiOutlineCloudUpload,
  AiOutlineDelete,
  AiOutlineLink,
} from "react-icons/ai";
import { uploadImg, delImg } from "../features/upload/uploadSlice";
import {
  extractUploadResponseUrl,
  getProductImagePreviewUrl,
  isCloudinaryPublicId,
  isHttpImageUrl,
  toProductImageRecord,
} from "../utils/imageUrl";

export const IMAGE_SOURCE_MODES = {
  upload: "upload",
  link: "link",
};

const ProductImagePicker = ({
  images = [],
  onChange,
  maxImages = 5,
  title = "Product Media & Photos",
  subtitle = "Upload to Cloudinary or paste direct image URLs",
}) => {
  const dispatch = useDispatch();
  const [imageMode, setImageMode] = useState(IMAGE_SOURCE_MODES.upload);
  const [linkInput, setLinkInput] = useState("");
  const [isUploading, setIsUploading] = useState(false);

  const normalizedImages = (images || [])
    .map((img) => toProductImageRecord(img))
    .filter(Boolean);

  const setImages = (next) => {
    onChange?.(next);
  };

  const handleImageDrop = async (acceptedFiles) => {
    if (!acceptedFiles?.length) return;
    if (normalizedImages.length >= maxImages) {
      toast.warn(`Maximum ${maxImages} images allowed.`);
      return;
    }
    setIsUploading(true);
    try {
      const res = await dispatch(uploadImg(acceptedFiles));
      const payload = res.payload;
      const uploadedList = Array.isArray(payload) ? payload : payload ? [payload] : [];
      const mapped = uploadedList
        .map((item) => toProductImageRecord(item) || toProductImageRecord(extractUploadResponseUrl(item)))
        .filter(Boolean);
      if (!mapped.length) {
        toast.error("Failed to upload image(s).");
        return;
      }
      const room = maxImages - normalizedImages.length;
      setImages([...normalizedImages, ...mapped.slice(0, room)]);
      toast.success(`${Math.min(mapped.length, room)} image(s) uploaded.`);
    } catch {
      toast.error("Failed to upload image(s).");
    } finally {
      setIsUploading(false);
    }
  };

  const handleApplyImageLink = () => {
    if (normalizedImages.length >= maxImages) {
      toast.warn(`Maximum ${maxImages} images allowed.`);
      return;
    }
    const record = toProductImageRecord(linkInput.trim());
    if (!record) {
      toast.error("Paste a valid image URL (https://...).");
      return;
    }
    const duplicate = normalizedImages.some(
      (img) => getProductImagePreviewUrl(img) === record.secure_url
    );
    if (duplicate) {
      toast.info("This image is already in the gallery.");
      return;
    }
    setImages([...normalizedImages, record]);
    setLinkInput("");
    toast.success("Image link added.");
  };

  const handleImageDelete = async (img) => {
    const publicId = img?.public_id;
    if (isCloudinaryPublicId(publicId)) {
      try {
        await dispatch(delImg(publicId));
      } catch {
        /* still remove from form state */
      }
    }
    const preview = getProductImagePreviewUrl(img);
    setImages(
      normalizedImages.filter(
        (entry) =>
          entry.public_id !== publicId &&
          getProductImagePreviewUrl(entry) !== preview
      )
    );
    toast.info("Image removed.");
  };

  const renderModeToggle = () => (
    <div className="inline-flex rounded-xl border border-gray-200 bg-gray-50 p-1 mb-4">
      <button
        type="button"
        onClick={() => setImageMode(IMAGE_SOURCE_MODES.upload)}
        className={`inline-flex items-center gap-1.5 px-3 py-2 rounded-lg text-xs font-semibold transition ${
          imageMode === IMAGE_SOURCE_MODES.upload
            ? "bg-white text-emerald-700 shadow-sm"
            : "text-gray-600 hover:text-gray-800"
        }`}
      >
        <AiOutlineCloudUpload className="text-base" />
        Cloudinary upload
      </button>
      <button
        type="button"
        onClick={() => setImageMode(IMAGE_SOURCE_MODES.link)}
        className={`inline-flex items-center gap-1.5 px-3 py-2 rounded-lg text-xs font-semibold transition ${
          imageMode === IMAGE_SOURCE_MODES.link
            ? "bg-white text-emerald-700 shadow-sm"
            : "text-gray-600 hover:text-gray-800"
        }`}
      >
        <AiOutlineLink className="text-base" />
        Image link
      </button>
    </div>
  );

  return (
    <div>
      <p className="text-xs text-gray-500 mb-3">
        {subtitle} ({normalizedImages.length}/{maxImages})
      </p>
      {renderModeToggle()}

      {imageMode === IMAGE_SOURCE_MODES.link ? (
        <div className="flex flex-col sm:flex-row gap-3 mb-4 max-w-3xl">
          <input
            type="url"
            value={linkInput}
            onChange={(e) => setLinkInput(e.target.value)}
            placeholder="https://res.cloudinary.com/.../photo.jpg"
            className="flex-1 px-4 py-3 rounded-xl border border-gray-300 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20 focus:outline-none text-base"
          />
          <button
            type="button"
            onClick={handleApplyImageLink}
            disabled={normalizedImages.length >= maxImages}
            className="px-5 py-3 rounded-xl text-sm font-semibold text-white bg-emerald-600 hover:bg-emerald-700 disabled:opacity-50 transition"
          >
            Add link
          </button>
        </div>
      ) : (
        <Dropzone
          onDrop={handleImageDrop}
          multiple
          accept={{ "image/*": [] }}
          disabled={isUploading || normalizedImages.length >= maxImages}
        >
          {({ getRootProps, getInputProps, isDragActive }) => (
            <div
              {...getRootProps()}
              className={`border-2 border-dashed rounded-2xl p-8 text-center cursor-pointer transition mb-4 ${
                isDragActive
                  ? "border-emerald-500 bg-emerald-50/50"
                  : "border-gray-300 hover:border-emerald-500 bg-gray-50/50"
              } ${normalizedImages.length >= maxImages ? "opacity-50 cursor-not-allowed" : ""}`}
            >
              <input {...getInputProps()} />
              <div className="flex flex-col items-center justify-center gap-3">
                <div className="w-16 h-16 rounded-2xl bg-emerald-100/70 text-emerald-700 flex items-center justify-center text-3xl">
                  <AiOutlineCloudUpload />
                </div>
                <p className="text-base font-semibold text-gray-800">
                  {isUploading
                    ? "Uploading..."
                    : "Click or drag images here (Cloudinary)"}
                </p>
                <p className="text-sm text-gray-400">PNG, JPG, WEBP up to 10MB each</p>
              </div>
            </div>
          )}
        </Dropzone>
      )}

      {isUploading && imageMode === IMAGE_SOURCE_MODES.upload && (
        <div className="flex items-center justify-center gap-2 py-2 text-sm text-emerald-700 font-semibold animate-pulse mb-4">
          <div className="w-5 h-5 rounded-full border-2 border-emerald-600 border-t-transparent animate-spin" />
          Uploading to cloud...
        </div>
      )}

      {normalizedImages.length > 0 && (
        <div>
          <h4 className="text-sm font-bold uppercase tracking-wider text-gray-600 mb-3">
            Gallery ({normalizedImages.length})
          </h4>
          <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
            {normalizedImages.map((img, idx) => {
              const src = getProductImagePreviewUrl(img);
              return (
                <div
                  key={img.public_id || src || idx}
                  className="relative group rounded-xl overflow-hidden border border-gray-200 bg-gray-100 aspect-square shadow-sm"
                >
                  <img
                    src={src}
                    alt={`${title} ${idx + 1}`}
                    className="w-full h-full object-cover group-hover:scale-105 transition duration-300"
                  />
                  {!isCloudinaryPublicId(img.public_id) && (
                    <span className="absolute top-1 left-1 text-[10px] font-bold bg-black/50 text-white px-1.5 py-0.5 rounded">
                      Link
                    </span>
                  )}
                  <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 transition flex items-center justify-center">
                    <button
                      type="button"
                      onClick={() => handleImageDelete(img)}
                      className="p-2.5 rounded-full bg-red-600 text-white hover:bg-red-700 shadow-md transition"
                      title="Remove image"
                    >
                      <AiOutlineDelete size={20} />
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
};

export default ProductImagePicker;
