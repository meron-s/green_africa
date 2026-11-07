import React, { useEffect, useMemo } from "react";
import CustomInput from "../components/CustomInput";
import ReactQuill from "react-quill-new";
import "react-quill-new/dist/quill.snow.css";
import Dropzone from "react-dropzone";
import { delImg, uploadImg } from "../features/upload/uploadSlice";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useLocation, useNavigate } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";
import { useFormik } from "formik";
import {
  createBlogs,
  getABlog,
  getBlogs,
  resetState,
  updateABlog,
} from "../features/blogs/blogSlice";
import { invalidateCache } from "../features/cache/cacheSlice";
import { getCategories } from "../features/bcategory/bcategorySlice";
import { getSubCategories } from "../features/bSubCategory/bSubCategorySlice";
import { AiOutlineUpload, AiOutlineArrowLeft, AiOutlineClose, AiOutlineInfoCircle } from "react-icons/ai";
import { RiAdvertisementLine } from "react-icons/ri";

const schema = yup.object().shape({
  title: yup.string().trim().required("Title is required"),
  description: yup.string().trim().required("Description is required"),
  category: yup.string().required("Category is required"),
  subcategory: yup.string().required("Subcategory is required"),
});

const Addblog = () => {
  const dispatch = useDispatch();
  const navigate = useNavigate();
  const location = useLocation();
  const getBlogId = location.pathname.split("/")[3];
  const imgState = useSelector((state) => state?.upload?.images);
  const bCatState = useSelector((state) => state.bCategory.bCategories) || [];
  const subCatState = useSelector((state) => state.bSubcategory.bSubCategories) || [];
  const blogState = useSelector((state) => state.blogs);

  const {
    isSuccess,
    isError,
    isLoading,
    createdBlog,
    blogName,
    blogDesc,
    blogCategory,
    blogSubcategory,
    blogImages,
    updatedBlog,
  } = blogState;

  useEffect(() => {
    dispatch(getCategories());
    dispatch(getSubCategories());
    if (getBlogId !== undefined) {
      dispatch(getABlog(getBlogId));
    } else {
      dispatch(resetState());
    }
  }, [dispatch, getBlogId]);

  const user = JSON.parse(localStorage.getItem("user") || "null");
  const basePath = user?.role === "merchant" ? "/merchant" : user?.role === "superAdmin" ? "/superAdmin" : "/admin";

  useEffect(() => {
    if (isSuccess && createdBlog) {
      toast.success("Ad / Post created successfully!");
      navigate(`${basePath}/blog-list`);
    }
    if (isSuccess && updatedBlog) {
      toast.success("Ad / Post updated successfully!");
      navigate(`${basePath}/blog-list`);
    }
    if (isError) {
      toast.error("Something went wrong!");
    }
  }, [isSuccess, isError, createdBlog, updatedBlog, navigate, basePath]);

  const img = useMemo(() => {
    const arr = [];
    imgState?.forEach((i) => {
      if (i?.public_id && i?.secure_url) {
        arr.push({
          public_id: i.public_id,
          secure_url: i.secure_url,
        });
      }
    });
    return arr;
  }, [imgState]);

  const imgshow = useMemo(() => {
    if (!Array.isArray(blogImages)) return [];
    return blogImages
      .filter((i) => i && i.public_id && i.secure_url)
      .map((i) => ({
        public_id: i.public_id,
        secure_url: i.secure_url,
      }));
  }, [blogImages]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      title: blogName || "",
      description: blogDesc || "",
      category: blogCategory || "",
      subcategory: blogSubcategory || "",
      images: blogImages || [],
      PostedByuserId: "",
    },
    validationSchema: schema,
    onSubmit: async (values) => {
      if (getBlogId !== undefined) {
        const data = { id: getBlogId, blogData: values };
        const result = await dispatch(updateABlog(data));
        if (result.meta.requestStatus === "fulfilled") {
          toast.success("Ad / Post updated successfully");
          dispatch(invalidateCache("blogs"));
          dispatch(getBlogs());
          navigate(`${basePath}/blog-list`);
        } else {
          toast.error("Update failed");
        }
      } else {
        const result = await dispatch(createBlogs(values));
        if (result.meta.requestStatus === "fulfilled") {
          toast.success("Ad / Post added successfully");
          formik.resetForm();
          dispatch(invalidateCache("blogs"));
          dispatch(getBlogs());
          navigate(`${basePath}/blog-list`);
        } else {
          toast.error("Create failed");
        }
      }
    },
  });

  useEffect(() => {
    if (img.length > 0) {
      formik.setFieldValue("images", [...(formik.values.images || []), ...img]);
    }
  }, [img]);

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    if (user && !formik.values.PostedByuserId) {
      formik.setFieldValue("PostedByuserId", user._id || "");
    }
  }, [formik.values.PostedByuserId]);

  return (
    <div className="max-w-4xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            {getBlogId !== undefined ? "Edit" : "Post"} Announcement / Ad
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Publish market announcements, agronomist advice, and featured ads
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate(`${basePath}/blog-list`)}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to List
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <RiAdvertisementLine />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Post Information</h2>
            <p className="text-sm text-gray-500">Enter title, select category taxonomy, and write your content</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Post / Ad Title"
            name="title"
            onChng={formik.handleChange("title")}
            onBlr={formik.handleBlur("title")}
            val={formik.values.title}
            error={formik.errors.title}
            touched={formik.touched.title}
            placeholder="e.g. Organic Pest Management Workshop - 2026"
            i_id="blogTitle"
          />

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Category <span className="text-red-500">*</span>
              </label>
              <select
                name="category"
                onChange={formik.handleChange("category")}
                onBlur={formik.handleBlur("category")}
                value={formik.values.category}
                className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] ${
                  formik.touched.category && formik.errors.category
                    ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                    : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
                } focus:outline-none focus:ring-2`}
              >
                <option value="">Select Category</option>
                {bCatState.map((cat, idx) => (
                  <option key={cat._id || idx} value={cat.title}>
                    {cat.title}
                  </option>
                ))}
              </select>
              {formik.touched.category && formik.errors.category && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.category}
                </p>
              )}
            </div>

            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Subcategory <span className="text-red-500">*</span>
              </label>
              <select
                name="subcategory"
                onChange={formik.handleChange("subcategory")}
                onBlur={formik.handleBlur("subcategory")}
                value={formik.values.subcategory}
                className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] ${
                  formik.touched.subcategory && formik.errors.subcategory
                    ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                    : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
                } focus:outline-none focus:ring-2`}
              >
                <option value="">Select Subcategory</option>
                {subCatState.map((subcat, idx) => (
                  <option key={subcat._id || idx} value={subcat.title}>
                    {subcat.title}
                  </option>
                ))}
              </select>
              {formik.touched.subcategory && formik.errors.subcategory && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.subcategory}
                </p>
              )}
            </div>
          </div>

          <div>
            <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
              Description / Body <span className="text-red-500">*</span>
            </label>
            <div className="rounded-xl overflow-hidden border border-gray-200 focus-within:border-emerald-600 focus-within:ring-2 focus-within:ring-emerald-600/20">
              <ReactQuill
                theme="snow"
                value={formik.values.description}
                onChange={(content) => formik.setFieldValue("description", content)}
                onBlur={() => formik.setFieldTouched("description", true)}
                className="bg-white min-h-[160px]"
              />
            </div>
            {formik.touched.description && formik.errors.description && (
              <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                <AiOutlineInfoCircle /> {formik.errors.description}
              </p>
            )}
          </div>

          <div>
            <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
              Media & Images
            </label>
            <div className="rounded-2xl border-2 border-dashed border-gray-200 hover:border-emerald-500 transition-colors p-6 bg-gray-50/50 text-center cursor-pointer">
              <Dropzone onDrop={(acceptedFiles) => dispatch(uploadImg(acceptedFiles))}>
                {({ getRootProps, getInputProps }) => (
                  <div {...getRootProps()} className="flex flex-col items-center justify-center gap-2">
                    <input {...getInputProps()} />
                    <div className="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center text-2xl">
                      <AiOutlineUpload />
                    </div>
                    <p className="text-base font-medium text-gray-700">
                      Click or drag images here to upload
                    </p>
                    <p className="text-sm text-gray-400">PNG, JPG, or WEBP up to 5MB</p>
                  </div>
                )}
              </Dropzone>
            </div>

            <div className="flex flex-wrap gap-4 mt-4">
              {img?.map((i, j) => (
                <div className="relative group rounded-xl overflow-hidden border border-gray-200 shadow-xs" key={`new-${j}`}>
                  <button
                    type="button"
                    onClick={() => dispatch(delImg(i.public_id))}
                    className="absolute top-2 right-2 w-7 h-7 bg-red-600 hover:bg-red-700 text-white rounded-full flex items-center justify-center text-xs shadow-md transition"
                  >
                    <AiOutlineClose />
                  </button>
                  <img src={i.secure_url} alt="" className="w-28 h-28 object-cover rounded-xl" />
                </div>
              ))}
              {imgshow?.map((i, j) => (
                <div className="relative group rounded-xl overflow-hidden border border-gray-200 shadow-xs" key={`existing-${j}`}>
                  <button
                    type="button"
                    onClick={() => dispatch(delImg(i.public_id))}
                    className="absolute top-2 right-2 w-7 h-7 bg-red-600 hover:bg-red-700 text-white rounded-full flex items-center justify-center text-xs shadow-md transition"
                  >
                    <AiOutlineClose />
                  </button>
                  <img src={i.secure_url} alt="" className="w-28 h-28 object-cover rounded-xl" />
                </div>
              ))}
            </div>
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Publishing..." : getBlogId !== undefined ? "Update Post" : "Publish Post"}
            </button>
            <button
              type="button"
              onClick={() => navigate(`${basePath}/blog-list`)}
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

export default Addblog;