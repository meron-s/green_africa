import React, { useEffect, useRef, useState } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useNavigate, useParams } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import Dropzone from "react-dropzone";
import {
  createCategory,
  getAProductCategory,
  getCategories,
  resetState,
  updateAProductCategory,
} from "../features/pcategory/pcategorySlice";
import { uploadImg } from "../features/upload/uploadSlice";
import { BiCategoryAlt } from "react-icons/bi";
import {
  AiOutlineArrowLeft,
  AiOutlineCloudUpload,
  AiOutlineDelete,
  AiOutlineLink,
  AiOutlineLoading3Quarters,
} from "react-icons/ai";
import { getDashboardBasePath } from "../utils/dashboardPath";
import {
  extractImageUrl,
  extractUploadResponseUrl,
  isHttpImageUrl,
} from "../utils/imageUrl";
import { getApiErrorMessage } from "../utils/apiError";

const schema = yup.object().shape({
  title: yup.string().trim().required("Category Name is required"),
  image: yup.string().nullable(),
});

const IMAGE_MODES = {
  upload: "upload",
  link: "link",
};

const Addcat = () => {
  const dispatch = useDispatch();
  const { id: categoryId } = useParams();
  const isEditMode = Boolean(categoryId);
  const navigate = useNavigate();
  const basePath = getDashboardBasePath();
  const newCategory = useSelector((state) => state.pCategory);
  const { isLoading, categoryName, categoryImage } = newCategory;

  const [imageUrl, setImageUrl] = useState("");
  const [imageMode, setImageMode] = useState(IMAGE_MODES.upload);
  const [linkInput, setLinkInput] = useState("");
  const [isUploading, setIsUploading] = useState(false);
  const latestImageRef = useRef("");

  useEffect(() => {
    if (isEditMode) {
      dispatch(getAProductCategory(categoryId));
    } else {
      dispatch(resetState());
      setImageUrl("");
      setLinkInput("");
      latestImageRef.current = "";
      setImageMode(IMAGE_MODES.upload);
    }
  }, [dispatch, isEditMode, categoryId]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      title: categoryName || "",
      image: extractImageUrl(categoryImage) || "",
      PostedByuserId: "",
    },
    validationSchema: schema,
    onSubmit: async (values) => {
      try {
        let resolvedImage =
          extractImageUrl(latestImageRef.current) ||
          extractImageUrl(values.image) ||
          extractImageUrl(imageUrl);

        if (imageMode === IMAGE_MODES.link) {
          const fromField = extractImageUrl(linkInput.trim());
          if (fromField && isHttpImageUrl(fromField)) {
            resolvedImage = fromField;
          }
        }

        const payload = {
          title: values.title.trim(),
          image: resolvedImage || "",
          PostedByuserId: values.PostedByuserId,
        };

        if (isEditMode) {
          await dispatch(
            updateAProductCategory({ id: categoryId, pCatData: payload })
          ).unwrap();
          toast.success("Category updated successfully!");
        } else {
          await dispatch(createCategory(payload)).unwrap();
          toast.success("Category created successfully!");
        }
        await dispatch(getCategories()).unwrap();
        dispatch(resetState());
        navigate(`${basePath}/list-category`, { replace: true });
      } catch (error) {
        toast.error(getApiErrorMessage(error));
      }
    },
  });

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    if (user && !formik.values.PostedByuserId) {
      formik.setFieldValue("PostedByuserId", user._id || "");
    }
  }, [formik.values.PostedByuserId]);

  useEffect(() => {
    const normalized = extractImageUrl(categoryImage);
    if (normalized) {
      setImageUrl(normalized);
      setLinkInput(normalized);
      latestImageRef.current = normalized;
      formik.setFieldValue("image", normalized);
    }
  }, [categoryImage]);

  const syncImage = (url) => {
    const normalized = extractImageUrl(url);
    latestImageRef.current = normalized;
    setImageUrl(normalized);
    formik.setFieldValue("image", normalized);
    if (normalized) {
      setLinkInput(normalized);
    }
  };

  const handleImageDrop = async (acceptedFiles) => {
    if (!acceptedFiles || !acceptedFiles.length) return;
    setIsUploading(true);
    try {
      const uploaded = await dispatch(uploadImg(acceptedFiles)).unwrap();
      const uploadedUrl = extractUploadResponseUrl(uploaded);
      if (!uploadedUrl) {
        toast.error("Failed to upload category image.");
        return;
      }
      syncImage(uploadedUrl);
      toast.success("Category image uploaded successfully!");
    } catch (err) {
      toast.error("Failed to upload image.");
    } finally {
      setIsUploading(false);
    }
  };

  const handleApplyImageLink = () => {
    const normalized = extractImageUrl(linkInput.trim());
    if (!isHttpImageUrl(normalized)) {
      toast.error("Paste a valid image URL starting with http:// or https://");
      return;
    }
    syncImage(normalized);
    toast.success("Image link applied.");
  };

  const handleRemoveImage = () => {
    setImageUrl("");
    setLinkInput("");
    latestImageRef.current = "";
    formik.setFieldValue("image", "");
    toast.info("Category image removed.");
  };

  const renderModeToggle = () => (
    <div className="inline-flex rounded-xl border border-gray-200 bg-gray-50 p-1 mb-3">
      <button
        type="button"
        onClick={() => setImageMode(IMAGE_MODES.upload)}
        className={`inline-flex items-center gap-1.5 px-3 py-2 rounded-lg text-xs font-semibold transition ${
          imageMode === IMAGE_MODES.upload
            ? "bg-white text-emerald-700 shadow-sm"
            : "text-gray-600 hover:text-gray-800"
        }`}
      >
        <AiOutlineCloudUpload className="text-base" />
        Cloudinary upload
      </button>
      <button
        type="button"
        onClick={() => setImageMode(IMAGE_MODES.link)}
        className={`inline-flex items-center gap-1.5 px-3 py-2 rounded-lg text-xs font-semibold transition ${
          imageMode === IMAGE_MODES.link
            ? "bg-white text-emerald-700 shadow-sm"
            : "text-gray-600 hover:text-gray-800"
        }`}
      >
        <AiOutlineLink className="text-base" />
        Image link
      </button>
    </div>
  );

  const renderPreview = () =>
    imageUrl ? (
      <div className="relative group rounded-2xl overflow-hidden border border-gray-200 bg-gray-50 p-3 max-w-sm mb-4">
        <div className="relative aspect-video w-full rounded-xl overflow-hidden bg-gray-100">
          <img
            src={imageUrl}
            alt={formik.values.title || "Category image"}
            className="w-full h-full object-cover"
            onError={() => toast.error("Could not load image preview. Check the URL.")}
          />
          <div className="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center gap-3">
            <button
              type="button"
              onClick={handleRemoveImage}
              className="p-2.5 bg-red-600 hover:bg-red-700 text-white rounded-xl shadow-md transition"
              title="Remove image"
            >
              <AiOutlineDelete className="text-lg" />
            </button>
          </div>
        </div>
        <div className="mt-2.5 flex items-center justify-between gap-2">
          <span className="text-xs font-medium text-emerald-700 bg-emerald-50 px-2.5 py-1 rounded-md shrink-0">
            {imageMode === IMAGE_MODES.link ? "Link set" : "Uploaded"}
          </span>
          {imageMode === IMAGE_MODES.upload && (
            <Dropzone onDrop={handleImageDrop} multiple={false} accept={{ "image/*": [] }}>
              {({ getRootProps, getInputProps }) => (
                <div {...getRootProps()}>
                  <input {...getInputProps()} />
                  <button
                    type="button"
                    className="text-xs font-semibold text-emerald-600 hover:text-emerald-700 hover:underline cursor-pointer"
                  >
                    Change file
                  </button>
                </div>
              )}
            </Dropzone>
          )}
        </div>
      </div>
    ) : null;

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            {isEditMode ? "Edit" : "Add"} Category
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Organize crops, equipment, and agricultural inputs with custom images
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate(`${basePath}/list-category`)}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Categories
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <BiCategoryAlt />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Category Details</h2>
            <p className="text-sm text-gray-500">
              Provide a clear title and image for this agricultural category
            </p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Category Name"
            name="title"
            onChng={formik.handleChange("title")}
            onBlr={formik.handleBlur("title")}
            val={formik.values.title}
            error={formik.errors.title}
            touched={formik.touched.title}
            i_id="catTitle"
          />

          <div className="space-y-2">
            <label className="block text-sm font-semibold text-gray-700">Category Image</label>
            <p className="text-xs text-gray-500 mb-2">
              Upload to Cloudinary or paste a direct image URL (saved to the database for web and
              mobile).
            </p>

            {renderModeToggle()}
            {renderPreview()}

            {imageMode === IMAGE_MODES.link ? (
              <div className="space-y-3 max-w-xl">
                <CustomInput
                  type="url"
                  label="Image URL"
                  name="categoryImageLink"
                  onChng={(e) => setLinkInput(e.target.value)}
                  onBlr={() => {}}
                  val={linkInput}
                  i_id="catImageLink"
                  placeholder="https://res.cloudinary.com/.../image.jpg"
                />
                <button
                  type="button"
                  onClick={handleApplyImageLink}
                  className="inline-flex items-center justify-center px-5 py-2.5 rounded-xl text-sm font-semibold text-white bg-emerald-600 hover:bg-emerald-700 transition"
                >
                  Apply link
                </button>
                <p className="text-xs text-gray-500">
                  Use a direct link to PNG, JPG, WEBP, or SVG. Click Apply link to preview, then save
                  the category.
                </p>
              </div>
            ) : !imageUrl ? (
              <Dropzone onDrop={handleImageDrop} multiple={false} accept={{ "image/*": [] }}>
                {({ getRootProps, getInputProps, isDragActive }) => (
                  <div
                    {...getRootProps()}
                    className={`border-2 border-dashed rounded-2xl p-8 text-center cursor-pointer transition flex flex-col items-center justify-center ${
                      isDragActive
                        ? "border-emerald-500 bg-emerald-50/50"
                        : "border-gray-300 hover:border-emerald-400 bg-gray-50/50"
                    }`}
                  >
                    <input {...getInputProps()} />
                    {isUploading ? (
                      <div className="flex flex-col items-center gap-2 py-4">
                        <AiOutlineLoading3Quarters className="text-3xl text-emerald-600 animate-spin" />
                        <p className="text-sm font-medium text-gray-700">Uploading category image...</p>
                      </div>
                    ) : (
                      <>
                        <div className="w-14 h-14 rounded-2xl bg-emerald-50 text-emerald-600 flex items-center justify-center text-3xl mb-3 shadow-inner">
                          <AiOutlineCloudUpload />
                        </div>
                        <p className="text-sm font-semibold text-gray-800">
                          Click to upload or drag & drop image
                        </p>
                        <p className="text-xs text-gray-500 mt-1">
                          PNG, JPG, WEBP, or SVG up to 10MB
                        </p>
                      </>
                    )}
                  </div>
                )}
              </Dropzone>
            ) : null}
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading || isUploading}
            >
              {isLoading ? "Saving..." : isEditMode ? "Update Category" : "Add Category"}
            </button>
            <button
              type="button"
              onClick={() => navigate(`${basePath}/list-category`)}
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-gray-700 bg-gray-100 hover:bg-gray-200 transition"
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default Addcat;
