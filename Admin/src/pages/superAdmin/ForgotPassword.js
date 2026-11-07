import React, { useState } from "react";
import { useFormik } from "formik";
import * as yup from "yup";
import { useDispatch } from "react-redux";
import { useNavigate, Link } from "react-router-dom";
import CustomInput from "../../components/CustomInput";
import { forgotPassword } from "../../features/ForgotPassword/ForgotPasswordSlice";
import { MdOutlineMail } from "react-icons/md";
import { AiOutlineArrowLeft } from "react-icons/ai";

const schema = yup.object().shape({
  email: yup
    .string()
    .email("Email should be valid")
    .required("Email is required"),
});

const ForgotPassword = () => {
  const [message, setMessage] = useState("");
  const [errorMessage, setErrorMessage] = useState("");
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const formik = useFormik({
    initialValues: {
      email: "",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      setMessage("");
      setErrorMessage("");
      dispatch(forgotPassword(values.email))
        .then(() => {
          setMessage("Password reset link sent to your email!");
          setTimeout(() => navigate("/"), 3000);
        })
        .catch(() => setErrorMessage("Error sending reset link"));
    },
  });

  return (
    <div className="min-h-screen bg-gray-50 flex flex-col justify-center items-center py-10 px-4 sm:px-6 lg:px-8">
      <div className="w-full max-w-md">
        <div className="text-center mb-6">
          <div className="w-14 h-14 rounded-2xl bg-emerald-100 text-emerald-700 mx-auto flex items-center justify-center text-2xl font-bold shadow-xs">
            <MdOutlineMail />
          </div>
          <h1 className="mt-4 text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            Forgot Password
          </h1>
          <p className="mt-1 text-sm sm:text-base text-gray-500">
            Enter your email address and we'll send you a password reset link
          </p>
        </div>

        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          {message && (
            <div className="mb-5 p-3.5 rounded-xl bg-emerald-50 border border-emerald-200 text-sm text-emerald-700 font-medium">
              {typeof message === "string" ? message : "Reset link sent!"}
            </div>
          )}

          {errorMessage && (
            <div className="mb-5 p-3.5 rounded-xl bg-red-50 border border-red-200 text-sm text-red-600 font-medium">
              {errorMessage}
            </div>
          )}

          <form onSubmit={formik.handleSubmit} className="space-y-5">
            <CustomInput
              type="email"
              label="Email Address"
              id="email"
              name="email"
              placeholder="e.g. user@greenafricafarm.com"
              onChng={formik.handleChange("email")}
              onBlr={formik.handleBlur("email")}
              val={formik.values.email}
              error={formik.errors.email}
              touched={formik.touched.email}
            />

            <button
              type="submit"
              className="w-full inline-flex items-center justify-center px-6 py-4 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition mt-2"
            >
              Send Reset Link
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

export default ForgotPassword;
