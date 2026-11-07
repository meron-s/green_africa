import React, { useEffect, useState } from "react";
import { useSearchParams, useNavigate, Link } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";
import { resetPassword } from "../../features/ResetPassword/ResetPasswordSlice";
import { useFormik } from "formik";
import * as Yup from "yup";
import CustomInput from "../../components/CustomInput";
import { RiLockPasswordLine } from "react-icons/ri";
import { AiOutlineArrowLeft } from "react-icons/ai";

const validationSchema = Yup.object({
  currentPassword: Yup.string().required("Current password is required"),
  newPassword: Yup.string().min(6, "Password must be at least 6 characters").required("New password is required"),
  confirmPassword: Yup.string()
    .oneOf([Yup.ref("newPassword"), null], "Passwords must match")
    .required("Confirm password is required"),
});

const ResetPassword = () => {
  const [searchParams] = useSearchParams();
  const token = searchParams.get("token");

  const dispatch = useDispatch();
  const navigate = useNavigate();

  const { loading, successMessage, errorMessage } = useSelector(
    (state) => state.resetPassword
  );

  const [error, setError] = useState("");

  const formik = useFormik({
    initialValues: {
      currentPassword: "",
      newPassword: "",
      confirmPassword: "",
    },
    validationSchema,
    onSubmit: (values) => {
      dispatch(
        resetPassword({
          token,
          currentPassword: values.currentPassword,
          newPassword: values.newPassword,
        })
      );
    },
  });

  useEffect(() => {
    if (successMessage) {
      setTimeout(() => {
        navigate("/PasswordChangeSuccessPage");
      }, 1500);
    }
  }, [successMessage, navigate]);

  useEffect(() => {
    if (errorMessage) {
      if (typeof errorMessage === "object" && errorMessage.message) {
        setError(errorMessage.message);
      } else {
        setError(errorMessage);
      }
    }
  }, [errorMessage]);

  return (
    <div className="min-h-screen bg-gray-50 flex flex-col justify-center items-center py-10 px-4 sm:px-6 lg:px-8">
      <div className="w-full max-w-md">
        <div className="text-center mb-6">
          <div className="w-14 h-14 rounded-2xl bg-emerald-100 text-emerald-700 mx-auto flex items-center justify-center text-2xl font-bold shadow-xs">
            <RiLockPasswordLine />
          </div>
          <h1 className="mt-4 text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            Reset Password
          </h1>
          <p className="mt-1 text-sm sm:text-base text-gray-500">
            Enter your current password and choose a strong new password
          </p>
        </div>

        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          {error && (
            <div className="mb-5 p-3.5 rounded-xl bg-red-50 border border-red-200 text-sm text-red-600 font-medium">
              {error}
            </div>
          )}

          {successMessage && (
            <div className="mb-5 p-3.5 rounded-xl bg-emerald-50 border border-emerald-200 text-sm text-emerald-700 font-medium">
              {typeof successMessage === "string" ? successMessage : "Password updated successfully!"}
            </div>
          )}

          <form onSubmit={formik.handleSubmit} className="space-y-5">
            <CustomInput
              id="currentPassword"
              type="password"
              label="Current Password"
              placeholder="••••••••"
              name="currentPassword"
              val={formik.values.currentPassword}
              onChng={formik.handleChange("currentPassword")}
              onBlr={formik.handleBlur("currentPassword")}
              error={formik.errors.currentPassword}
              touched={formik.touched.currentPassword}
            />

            <CustomInput
              id="newPassword"
              type="password"
              label="New Password"
              placeholder="••••••••"
              name="newPassword"
              val={formik.values.newPassword}
              onChng={formik.handleChange("newPassword")}
              onBlr={formik.handleBlur("newPassword")}
              error={formik.errors.newPassword}
              touched={formik.touched.newPassword}
            />

            <CustomInput
              id="confirmPassword"
              type="password"
              label="Confirm New Password"
              placeholder="••••••••"
              name="confirmPassword"
              val={formik.values.confirmPassword}
              onChng={formik.handleChange("confirmPassword")}
              onBlr={formik.handleBlur("confirmPassword")}
              error={formik.errors.confirmPassword}
              touched={formik.touched.confirmPassword}
            />

            <button
              type="submit"
              disabled={loading}
              className="w-full inline-flex items-center justify-center px-6 py-4 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50 mt-2"
            >
              {loading ? "Resetting Password..." : "Reset Password"}
            </button>
          </form>

          <div className="mt-6 text-center">
            <Link
              to="/"
              className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800"
            >
              <AiOutlineArrowLeft /> Back to Login
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
};

export default ResetPassword;
