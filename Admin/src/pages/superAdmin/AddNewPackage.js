import React, { useEffect } from "react";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import CustomInput from "../../components/CustomInput";
import {
  createPackage,
  getPackage,
  resetState,
  updatePackage,
} from "../../features/package/packageSlicer";
import { LuPackageCheck } from "react-icons/lu";
import { AiOutlineArrowLeft } from "react-icons/ai";

const schema = yup.object().shape({
  name: yup.string().trim().required("Package Name is required"),
  duration: yup
    .number()
    .positive("Duration must be a positive number")
    .required("Duration is required"),
  amount: yup
    .number()
    .positive("Amount must be a positive number")
    .required("Amount is required"),
});

const AddPackage = () => {
  const dispatch = useDispatch();
  const location = useLocation();
  const navigate = useNavigate();
  const packageId = location.pathname.split("/")[3];

  const packageState = useSelector((state) => state.package);
  const { isSuccess, isError, isLoading, createdPackage, updatedPackage, packageDetails } = packageState;

  useEffect(() => {
    if (packageId !== undefined) {
      dispatch(getPackage(packageId));
    } else {
      dispatch(resetState());
    }
  }, [dispatch, packageId]);

  useEffect(() => {
    if (isSuccess && createdPackage) {
      toast.success("Package added successfully!");
      navigate("/superAdmin/List-package");
    }
    if (isSuccess && updatedPackage) {
      toast.success("Package updated successfully!");
      navigate("/superAdmin/List-package");
    }
    if (isError) {
      toast.error("Something went wrong!");
    }
  }, [isSuccess, isError, createdPackage, updatedPackage, navigate]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      name: packageDetails?.name || "",
      duration: packageDetails?.duration || "",
      amount: packageDetails?.amount || "",
      createdByUserId: "",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      if (packageId !== undefined) {
        const data = { id: packageId, packageData: values };
        dispatch(updatePackage(data));
        dispatch(resetState());
      } else {
        dispatch(createPackage(values));
        formik.resetForm();
        setTimeout(() => {
          dispatch(resetState());
        }, 300);
      }
    },
  });

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    if (user && !formik.values.createdByUserId) {
      formik.setFieldValue("createdByUserId", user._id || "");
    }
  }, [formik.values.createdByUserId]);

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            {packageId !== undefined ? "Edit" : "Add"} Membership Tier
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Configure merchant subscription plans, validity length, and pricing
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate("/SuperAdmin/List-package")}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Packages
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <LuPackageCheck />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Package Parameters</h2>
            <p className="text-sm text-gray-500">Define the subscription duration and cost in ETB</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Package Name"
            name="name"
            onChng={formik.handleChange("name")}
            onBlr={formik.handleBlur("name")}
            val={formik.values.name}
            error={formik.errors.name}
            touched={formik.touched.name}
            placeholder="e.g. Gold Commercial Plan"
            i_id="package-name"
          />

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="number"
              label="Duration (in Months)"
              name="duration"
              onChng={formik.handleChange("duration")}
              onBlr={formik.handleBlur("duration")}
              val={formik.values.duration}
              error={formik.errors.duration}
              touched={formik.touched.duration}
              placeholder="e.g. 12"
              i_id="package-duration"
            />

            <CustomInput
              type="number"
              label="Amount (in ETB)"
              name="amount"
              onChng={formik.handleChange("amount")}
              onBlr={formik.handleBlur("amount")}
              val={formik.values.amount}
              error={formik.errors.amount}
              touched={formik.touched.amount}
              placeholder="e.g. 5000"
              i_id="package-amount"
            />
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Saving..." : packageId !== undefined ? "Update Package" : "Create Package"}
            </button>
            <button
              type="button"
              onClick={() => navigate("/SuperAdmin/List-package")}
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

export default AddPackage;
