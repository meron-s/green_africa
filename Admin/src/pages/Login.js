import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import * as yup from "yup";
import { useFormik } from "formik";
import { useDispatch, useSelector } from "react-redux";
import { login } from "../features/auth/authSlice";
import { FaUserTie, FaUserShield, FaEye, FaEyeSlash } from "react-icons/fa";
import agriShopIcon from "../assets/agri-shop-icon.svg";

let schema = yup.object().shape({
  email: yup
    .string()
    .email("Email should be valid")
    .required("Email is Required"),
  password: yup.string().required("Password is Required"),
  role: yup.string().required("Please select your role"),
});

const Login = () => {
  const dispatch = useDispatch();
  const navigate = useNavigate();
  const [selectedRole, setSelectedRole] = useState("admin");
  const [showPassword, setShowPassword] = useState(false);

  const { user, isError, isSuccess, isLoading, message } = useSelector(
    (state) => state.auth
  );

  const getDestinationForRole = (r) => {
    const normalized = String(r || "").trim().toLowerCase();
    if (normalized === "superadmin") return "/superAdmin";
    if (normalized === "admin") return "/admin";
    return null;
  };

  useEffect(() => {
    const existingUser = JSON.parse(localStorage.getItem("user"));
    if (existingUser?.token) {
      const redirectPath = getDestinationForRole(existingUser.role);
      if (redirectPath) navigate(redirectPath);
    }
  }, [navigate]);

  const formik = useFormik({
    initialValues: {
      email: "",
      password: "",
      role: "admin",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      dispatch(login(values));
    },
  });

  useEffect(() => {
    if (isSuccess && user) {
      const redirectPath = getDestinationForRole(user.role);
      if (redirectPath) navigate(redirectPath);
    }
  }, [user, isError, isSuccess, navigate]);

  const roles = [
    {
      id: "admin",
      label: "Admin",
      icon: <FaUserTie />,
      description: "Manage operations and platform listings",
    },
    {
      id: "superAdmin",
      label: "Super Admin",
      icon: <FaUserShield />,
      description: "Full system administration & controls",
    },
  ];

  return (
    <div className="gaf-auth-shell min-h-screen flex items-center justify-center p-4 sm:p-6 md:p-10 relative overflow-hidden bg-gradient-to-b from-white via-[#F7FAF8] to-[#EBF4EE]">
      <div
        className="absolute inset-0 opacity-[0.03] pointer-events-none"
        style={{
          backgroundImage: "radial-gradient(#1B4332 1px, transparent 1px)",
          backgroundSize: "28px 28px",
        }}
      />
      <div className="absolute top-0 right-0 w-96 h-96 bg-[#176B3A]/[0.04] rounded-full blur-3xl pointer-events-none" />
      <div className="absolute bottom-0 left-0 w-96 h-96 bg-[#2D6A4F]/[0.05] rounded-full blur-3xl pointer-events-none" />

      <div className="gaf-auth-card relative z-10 w-full max-w-xl border border-[rgba(27,67,50,0.12)] rounded-[24px] shadow-[0_30px_60px_-20px_rgba(27,67,50,0.22)] px-5 py-7 sm:px-10 sm:py-9 bg-white">
        <div className="flex items-center gap-3 mb-7">
          <img
            src={agriShopIcon}
            alt="Green Africa Farm"
            className="w-10 h-10 object-contain rounded-xl shadow-sm bg-white p-0.5"
          />
          <div>
            <div className="text-lg font-bold text-[#1B4332] tracking-tight">
              Green Africa Farm
            </div>
            <div className="text-xs font-semibold uppercase tracking-wider text-[#1B4332]">
              Operations Portal
            </div>
          </div>
        </div>

        <h1 className="text-3xl sm:text-4xl font-serif font-bold leading-tight mb-2 text-[#1B4332]">
          Welcome back
        </h1>
        <p className="text-base sm:text-lg mb-7 text-[#1B4332]/70">
          Log in to manage your catalog, merchants, and conversations.
        </p>

        <form onSubmit={formik.handleSubmit} className="space-y-5">
          <div>
            <label className="block text-sm font-bold mb-2 text-[#1B4332]">
              Login As *
            </label>
            <div className="grid grid-cols-2 gap-3">
              {roles.map((role) => (
                <button
                  key={role.id}
                  type="button"
                  onClick={() => {
                    setSelectedRole(role.id);
                    formik.setFieldValue("role", role.id);
                  }}
                  className={`p-4 rounded-2xl border-2 transition-all flex flex-col items-center justify-center text-center cursor-pointer ${
                    formik.values.role === role.id
                      ? "border-[#1B4332] bg-[#E8F5EF] shadow-sm"
                      : "border-[rgba(27,67,50,0.12)] hover:border-[#2D6A4F]/40 bg-white"
                  }`}
                >
                  <div className="text-2xl mb-1.5 text-[#1B4332]">{role.icon}</div>
                  <div className="text-sm font-bold text-[#1B4332]">{role.label}</div>
                </button>
              ))}
            </div>
            {formik.touched.role && formik.errors.role && (
              <p className="text-red-500 text-sm font-medium mt-1.5">
                {formik.errors.role}
              </p>
            )}
            {formik.values.role && (
              <p className="text-[#1B4332]/60 text-sm mt-2 text-center font-medium">
                {roles.find((r) => r.id === formik.values.role)?.description}
              </p>
            )}
          </div>

          <div>
            <label htmlFor="email" className="block text-sm font-bold mb-2 text-[#1B4332]">
              Email Address *
            </label>
            <input
              type="email"
              id="email"
              name="email"
              placeholder="name@yourfarm.com"
              onChange={formik.handleChange("email")}
              onBlur={formik.handleBlur("email")}
              value={formik.values.email}
              className="w-full min-h-[52px] border border-[rgba(27,67,50,0.15)] rounded-xl px-4 py-3.5 text-base bg-[#FDFCF8] text-[#1B4332] transition-all focus:outline-none focus:border-[#1B4332] focus:ring-2 focus:ring-[#1B4332]/20 placeholder:text-[#1B4332]/35"
            />
            {formik.touched.email && formik.errors.email && (
              <p className="text-red-500 text-sm font-medium mt-1.5">
                {formik.errors.email}
              </p>
            )}
          </div>

          <div>
            <label htmlFor="password" className="block text-sm font-bold mb-2 text-[#1B4332]">
              Password *
            </label>
            <div className="relative w-full">
              <input
                type={showPassword ? "text" : "password"}
                id="password"
                name="password"
                placeholder="Enter your password"
                onChange={formik.handleChange("password")}
                onBlur={formik.handleBlur("password")}
                value={formik.values.password}
                className="w-full min-h-[52px] border border-[rgba(27,67,50,0.15)] rounded-xl px-4 py-3.5 pr-12 text-base bg-[#FDFCF8] text-[#1B4332] transition-all focus:outline-none focus:border-[#1B4332] focus:ring-2 focus:ring-[#1B4332]/20 placeholder:text-[#1B4332]/35"
              />
              <button
                type="button"
                onClick={() => setShowPassword((prev) => !prev)}
                className="absolute right-3.5 top-1/2 -translate-y-1/2 text-gray-400 hover:text-[#1B4332] transition-colors p-1.5 focus:outline-none cursor-pointer"
                aria-label={showPassword ? "Hide password" : "Show password"}
                title={showPassword ? "Hide password" : "Show password"}
                tabIndex={-1}
              >
                {showPassword ? <FaEyeSlash className="w-5 h-5" /> : <FaEye className="w-5 h-5" />}
              </button>
            </div>
            {formik.touched.password && formik.errors.password && (
              <p className="text-red-500 text-sm font-medium mt-1.5">
                {formik.errors.password}
              </p>
            )}
          </div>

          {isError && (
            <div className="text-center text-red-700 text-sm font-semibold p-3 bg-red-50 rounded-xl border border-red-200">
              {typeof message === "string"
                ? (message === "Rejected" ? "Unable to connect to server (Network/CORS error)." : message)
                : message?.message === "Rejected"
                  ? "Unable to connect to server (Network/CORS error)."
                  : message?.message || "Invalid email or password."}
            </div>
          )}

          <button
            type="submit"
            disabled={isLoading}
            className={`w-full min-h-[52px] rounded-xl text-white text-base sm:text-lg font-bold transition-all border-0 cursor-pointer ${
              isLoading
                ? "bg-[#2D6A4F]/70 cursor-not-allowed"
                : "bg-[#1B4332] hover:bg-[#2D6A4F] hover:-translate-y-px active:translate-y-0 shadow-[0_8px_20px_rgba(27,67,50,0.28)]"
            }`}
          >
            {isLoading ? (
              <span className="inline-flex items-center justify-center gap-2">
                <svg className="animate-spin h-5 w-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                  <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                  <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z" />
                </svg>
                Logging In...
              </span>
            ) : (
              "Log in"
            )}
          </button>

          <div className="text-center pt-1">
            <button
              type="button"
              onClick={() => navigate("/")}
              className="text-sm sm:text-base font-semibold text-[#1B4332]/65 hover:text-[#1B4332] transition-colors bg-transparent border-0 cursor-pointer"
            >
              ← Back to Home
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default Login;
