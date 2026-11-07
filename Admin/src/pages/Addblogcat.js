import React, { useEffect } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
  createNewblogCat,
  getABlogCat,
  getCategories,
  resetState,
  updateABlogCat,
} from "../features/bcategory/bcategorySlice";
import { BiCategoryAlt } from "react-icons/bi";
import { AiOutlineArrowLeft } from "react-icons/ai";
import { getDashboardBasePath } from "../utils/dashboardPath";

const schema = yup.object().shape({
  title: yup.string().trim().required("Category Name is required"),
});

const Addblogcat = () => {
  const dispatch = useDispatch();
  const navigate = useNavigate();
  const location = useLocation();
  const getBlogCatId = location.pathname.split("/")[3];
  const basePath = getDashboardBasePath();
  const newBlogCategory = useSelector((state) => state.bCategory);
  const {
    isLoading,
    blogCatName,
  } = newBlogCategory;

  useEffect(() => {
    if (getBlogCatId !== undefined) {
      dispatch(getABlogCat(getBlogCatId));
    } else {
      dispatch(resetState());
    }
  }, [dispatch, getBlogCatId]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      title: blogCatName || "",
      PostedByuserId: "",
    },
    validationSchema: schema,
    onSubmit: async (values) => {
      try {
        if (getBlogCatId !== undefined) {
          await dispatch(updateABlogCat({ id: getBlogCatId, blogCatData: values })).unwrap();
          toast.success("Ad Category updated successfully!");
        } else {
          await dispatch(createNewblogCat(values)).unwrap();
          toast.success("Ad Category added successfully!");
        }
        dispatch(getCategories());
        navigate(`${basePath}/blog-category-list`);
      } catch (error) {
        toast.error(error?.message || "Something went wrong!");
      }
    },
  });

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    if (user && !formik.values.PostedByuserId) {
      formik.setFieldValue("PostedByuserId", user._id || "");
    }
  }, [formik.values.PostedByuserId]);

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            {getBlogCatId !== undefined ? "Edit" : "Add"} Ad / Post Category
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Define broad topics and channels for announcements and news
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate(`${basePath}/blog-category-list`)}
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
            <p className="text-sm text-gray-500">Provide a descriptive title for this post category</p>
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
            placeholder="e.g. Agronomy Best Practices"
            i_id="blogcat"
          />

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Saving..." : getBlogCatId !== undefined ? "Update Category" : "Add Category"}
            </button>
            <button
              type="button"
              onClick={() => navigate(`${basePath}/blog-category-list`)}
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

export default Addblogcat;
