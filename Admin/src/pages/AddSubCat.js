import React, { useEffect } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
    createSubCategory,
    getAProductSubCategory,
    getSubCategories,
    resetState,
    updateAProductSubCategory,
} from "../features/pSubCategory/pSubCategorySlice";
import { getCategories } from "../features/pcategory/pcategorySlice";
import { TbCategoryPlus } from "react-icons/tb";
import { AiOutlineArrowLeft, AiOutlineInfoCircle } from "react-icons/ai";
import { getDashboardBasePath } from "../utils/dashboardPath";

const schema = yup.object().shape({
    title: yup.string().trim().required("Subcategory Name is required"),
    category: yup.string().required("Parent Category is required"),
});

const AddSubCat = () => {
    const dispatch = useDispatch();
    const location = useLocation();
    const getPCatId = location.pathname.split("/")[3];
    const navigate = useNavigate();
    const basePath = getDashboardBasePath();
    const newCategory = useSelector((state) => state.pSubcategory);
    const catState = useSelector((state) => state.pCategory.pCategories) || [];
    const {
        isLoading,
        subCategoryName,
        parentCategory,
    } = newCategory;

    useEffect(() => {
        dispatch(getCategories());
        if (getPCatId !== undefined) {
            dispatch(getAProductSubCategory(getPCatId));
        } else {
            dispatch(resetState());
        }
    }, [dispatch, getPCatId]);

    const formik = useFormik({
        enableReinitialize: true,
        initialValues: {
            title: subCategoryName || "",
            category: parentCategory || "",
            PostedByuserId: ""
        },
        validationSchema: schema,
        onSubmit: async (values) => {
            try {
                if (getPCatId !== undefined) {
                    await dispatch(updateAProductSubCategory({ id: getPCatId, pSubCatData: values })).unwrap();
                    toast.success("Subcategory updated successfully!");
                } else {
                    await dispatch(createSubCategory(values)).unwrap();
                    toast.success("Subcategory added successfully!");
                }
                dispatch(getSubCategories());
                navigate(`${basePath}/list-subcategory`);
            } catch (error) {
                toast.error(error?.message || "Something went wrong!");
            }
        },
    });

    useEffect(() => {
        const user = JSON.parse(localStorage.getItem("user") || "null");
        if (user) {
            formik.setFieldValue("PostedByuserId", user._id || "");
        }
    }, []);

    return (
        <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
            <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
                <div>
                    <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
                        {getPCatId !== undefined ? "Edit" : "Add"} Subcategory
                    </h1>
                    <p className="text-sm sm:text-base text-gray-500 mt-1">
                        Define specialized sub-classifications for products
                    </p>
                </div>
                <button
                    type="button"
                    onClick={() => navigate(`${basePath}/list-subcategory`)}
                    className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
                >
                    <AiOutlineArrowLeft /> Back to Subcategories
                </button>
            </div>

            <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
                <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
                    <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
                        <TbCategoryPlus />
                    </div>
                    <div>
                        <h2 className="text-lg sm:text-xl font-bold text-gray-900">Subcategory Information</h2>
                        <p className="text-sm text-gray-500">Assign a parent category and subcategory name</p>
                    </div>
                </div>

                <form onSubmit={formik.handleSubmit} className="space-y-6">
                    <div>
                        <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                            Parent Category <span className="text-red-500">*</span>
                        </label>
                        <select
                            name="category"
                            value={formik.values.category}
                            onChange={formik.handleChange("category")}
                            onBlur={formik.handleBlur("category")}
                            className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] ${
                                formik.touched.category && formik.errors.category
                                    ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                                    : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
                            } focus:outline-none focus:ring-2`}
                        >
                            <option value="">Select Parent Category</option>
                            {catState.map((cat, idx) => (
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

                    <CustomInput
                        type="text"
                        label="Subcategory Name"
                        name="title"
                        onChng={formik.handleChange("title")}
                        onBlr={formik.handleBlur("title")}
                        val={formik.values.title}
                        error={formik.errors.title}
                        touched={formik.touched.title}
                        placeholder="e.g. Inorganic & Chemical Fertilizers"
                        i_id="subcatTitle"
                    />

                    <div className="pt-2 flex flex-col sm:flex-row gap-3">
                        <button
                            className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
                            type="submit"
                            disabled={isLoading}
                        >
                            {isLoading ? "Saving..." : getPCatId !== undefined ? "Update Subcategory" : "Add Subcategory"}
                        </button>
                        <button
                            type="button"
                            onClick={() => navigate(`${basePath}/list-subcategory`)}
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

export default AddSubCat;
