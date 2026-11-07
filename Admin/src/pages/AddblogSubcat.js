import React, { useEffect } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
  createSubCategory,
  getABlogSubCategory,
  getSubCategories,
  resetState,
  updateABlogSubCategory,
} from "../features/bSubCategory/bSubCategorySlice";
import { TbCategoryPlus } from "react-icons/tb";
import { AiOutlineArrowLeft } from "react-icons/ai";
import { getDashboardBasePath } from "../utils/dashboardPath";

const schema = yup.object().shape({
  title: yup.string().trim().required("Subcategory Name is required"),
});

const AddblogSubcat = () => {
  const dispatch = useDispatch();
  const location = useLocation();
  const getBCatId = location.pathname.split("/")[3];
  const navigate = useNavigate();
  const basePath = getDashboardBasePath();
  const newCategory = useSelector((state) => state.bSubcategory);
  const {
    isLoading,
    subCategoryName,
  } = newCategory;

  useEffect(() => {
    if (getBCatId !== undefined) {
      dispatch(getABlogSubCategory(getBCatId));
    } else {
      dispatch(resetState());
    }
  }, [dispatch, getBCatId]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      title: subCategoryName || "",
      PostedByuserId: "",
    },
    validationSchema: schema,
    onSubmit: async (values) => {
      try {
        if (getBCatId !== undefined) {
          await dispatch(updateABlogSubCategory({ id: getBCatId, pSubCatData: values })).unwrap();
          toast.success("Ad Subcategory updated successfully!");
        } else {
          await dispatch(createSubCategory(values)).unwrap();
          toast.success("Ad Subcategory added successfully!");
        }
        dispatch(getSubCategories());
        navigate(`${basePath}/blog-subcategory-list`);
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
            {getBCatId !== undefined ? "Edit" : "Add"} Ad / Post Subcategory
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Create specialized sub-classifications for news, tips, and promotions
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate(`${basePath}/blog-subcategory-list`)}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to List
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <TbCategoryPlus />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Subcategory Information</h2>
            <p className="text-sm text-gray-500">Provide a specific subcategory title</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Subcategory Name"
            name="title"
            onChng={formik.handleChange("title")}
            onBlr={formik.handleBlur("title")}
            val={formik.values.title}
            error={formik.errors.title}
            touched={formik.touched.title}
            placeholder="e.g. Pest Control Alerts"
            i_id="subcatName"
          />

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Saving..." : getBCatId !== undefined ? "Update Subcategory" : "Add Subcategory"}
            </button>
            <button
              type="button"
              onClick={() => navigate(`${basePath}/blog-subcategory-list`)}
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

export default AddblogSubcat;
