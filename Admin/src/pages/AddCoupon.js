import React, { useEffect } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useNavigate, useLocation } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
  createCoupon,
  getACoupon,
  resetState,
  updateACoupon,
} from "../features/coupon/couponSlice";
import { RiCoupon2Line } from "react-icons/ri";
import { AiOutlineArrowLeft } from "react-icons/ai";

const schema = yup.object().shape({
  name: yup.string().trim().required("Coupon Name is required"),
  expiry: yup.date().required("Expiry Date is required"),
  discount: yup
    .number()
    .min(1, "Discount must be at least 1%")
    .max(100, "Discount cannot exceed 100%")
    .required("Discount Percentage is required"),
});

const AddCoupon = () => {
  const dispatch = useDispatch();
  const location = useLocation();
  const navigate = useNavigate();
  const getCouponId = location.pathname.split("/")[3];
  const newCoupon = useSelector((state) => state.coupon);

  const {
    isSuccess,
    isError,
    isLoading,
    createdCoupon,
    couponName,
    couponDiscount,
    couponExpiry,
    updatedCoupon,
  } = newCoupon;

  const changeDateFormat = (date) => {
    if (!date) return "";
    const d = new Date(date);
    if (isNaN(d.getTime())) return "";
    return d.toISOString().split("T")[0];
  };

  useEffect(() => {
    if (getCouponId !== undefined) {
      dispatch(getACoupon(getCouponId));
    } else {
      dispatch(resetState());
    }
  }, [dispatch, getCouponId]);

  useEffect(() => {
    if (isSuccess && createdCoupon) {
      toast.success("Coupon added successfully!");
      navigate("/admin/coupon-list");
    }
    if (isSuccess && updatedCoupon) {
      toast.success("Coupon updated successfully!");
      navigate("/admin/coupon-list");
    }
    if (isError) {
      toast.error("Something went wrong!");
    }
  }, [isSuccess, isError, createdCoupon, updatedCoupon, navigate]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      name: couponName || "",
      expiry: changeDateFormat(couponExpiry) || "",
      discount: couponDiscount || "",
      PostedByuserId: "",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      if (getCouponId !== undefined) {
        const data = { id: getCouponId, couponData: values };
        dispatch(updateACoupon(data));
        dispatch(resetState());
      } else {
        dispatch(createCoupon(values));
        formik.resetForm();
        setTimeout(() => {
          dispatch(resetState());
        }, 300);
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
            {getCouponId !== undefined ? "Edit" : "Add"} Coupon
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Create promotional discount codes for farmers and customers
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate("/admin/coupon-list")}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Coupons
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-[#1B4332]700 flex items-center justify-center text-2xl font-bold">
            <RiCoupon2Line />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Coupon Details</h2>
            <p className="text-sm text-gray-500">Specify the coupon code, validity period, and percentage</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Coupon Code / Name"
            name="name"
            onChng={formik.handleChange("name")}
            onBlr={formik.handleBlur("name")}
            val={formik.values.name}
            error={formik.errors.name}
            touched={formik.touched.name}
            placeholder="e.g. HARVEST2026"
            i_id="couponName"
          />

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="date"
              label="Expiry Date"
              name="expiry"
              onChng={formik.handleChange("expiry")}
              onBlr={formik.handleBlur("expiry")}
              val={formik.values.expiry}
              error={formik.errors.expiry}
              touched={formik.touched.expiry}
              i_id="couponExpiry"
            />

            <CustomInput
              type="number"
              label="Discount Percentage (%)"
              name="discount"
              onChng={formik.handleChange("discount")}
              onBlr={formik.handleBlur("discount")}
              val={formik.values.discount}
              error={formik.errors.discount}
              touched={formik.touched.discount}
              placeholder="e.g. 15"
              i_id="couponDiscount"
            />
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Saving..." : getCouponId !== undefined ? "Update Coupon" : "Add Coupon"}
            </button>
            <button
              type="button"
              onClick={() => navigate("/admin/coupon-list")}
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

export default AddCoupon;
