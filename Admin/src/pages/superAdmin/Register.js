import React, { useEffect } from "react";
import CustomInput from "../../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import { registerUser, resetState } from "../../features/Register/registerslice";
import { FaUserShield } from "react-icons/fa";
import { AiOutlineArrowLeft } from "react-icons/ai";

const schema = yup.object().shape({
  firstname: yup.string().trim().required("First Name is required"),
  lastname: yup.string().trim().required("Last Name is required"),
  email: yup.string().email("Invalid email address").required("Email is required"),
  password: yup
    .string()
    .min(6, "Password must be at least 6 characters")
    .required("Initial Password is required"),
  mobile: yup
    .string()
    .matches(/^[0-9+ ]{9,15}$/, "Enter a valid phone number")
    .required("Mobile number is required"),
  whatsapp: yup.string().trim(),
  telegram: yup.string().trim(),
  role: yup.string().default("admin"),
});

const Register = () => {
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const { isSuccess, isError, errorMessage, isLoading } = useSelector((state) => state.register);

  useEffect(() => {
    if (isSuccess) {
      toast.success("Admin account created successfully! The new admin can now sign in at the Admin login page.");
      navigate("/superAdmin/adminList");
      dispatch(resetState());
    }
    if (isError) {
      toast.error(errorMessage || "Failed to create Admin account");
      dispatch(resetState());
    }
  }, [isSuccess, isError, errorMessage, navigate, dispatch]);

  const formik = useFormik({
    initialValues: {
      firstname: "",
      lastname: "",
      email: "",
      password: "",
      mobile: "",
      whatsapp: "",
      telegram: "",
      role: "admin",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      dispatch(registerUser(values));
    },
  });

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            Authorize New Marketplace Admin
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Provision authorized Admin credentials for marketplace catalog, product publishing and customer contacts.
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate("/superAdmin/adminList")}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Admins
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <FaUserShield />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Admin Account Details</h2>
            <p className="text-sm text-gray-500">Only Super Admin can authorize and manage Admin accounts.</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="text"
              label="First Name"
              name="firstname"
              onChng={formik.handleChange("firstname")}
              onBlr={formik.handleBlur("firstname")}
              val={formik.values.firstname}
              error={formik.errors.firstname}
              touched={formik.touched.firstname}
              placeholder="e.g. Abebe"
              i_id="firstName"
            />

            <CustomInput
              type="text"
              label="Last Name"
              name="lastname"
              onChng={formik.handleChange("lastname")}
              onBlr={formik.handleBlur("lastname")}
              val={formik.values.lastname}
              error={formik.errors.lastname}
              touched={formik.touched.lastname}
              placeholder="e.g. Bikila"
              i_id="lastName"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="email"
              label="Email Address"
              name="email"
              onChng={formik.handleChange("email")}
              onBlr={formik.handleBlur("email")}
              val={formik.values.email}
              error={formik.errors.email}
              touched={formik.touched.email}
              placeholder="e.g. admin@greenafricafarm.com"
              i_id="email"
            />

            <CustomInput
              type="tel"
              label="Phone Number"
              name="mobile"
              onChng={formik.handleChange("mobile")}
              onBlr={formik.handleBlur("mobile")}
              val={formik.values.mobile}
              error={formik.errors.mobile}
              touched={formik.touched.mobile}
              placeholder="e.g. +251912345678"
              i_id="mobile"
            />
          </div>

          <div>
            <CustomInput
              type="password"
              label="Initial Password"
              name="password"
              onChng={formik.handleChange("password")}
              onBlr={formik.handleBlur("password")}
              val={formik.values.password}
              error={formik.errors.password}
              touched={formik.touched.password}
              placeholder="Create a secure password (min 6 characters)"
              i_id="password"
            />
            <p className="text-xs text-gray-500 mt-1.5">
              The Admin will use this email and password to sign in at the Admin Operations Portal.
            </p>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="tel"
              label="WhatsApp Contact Number"
              name="whatsapp"
              onChng={formik.handleChange("whatsapp")}
              onBlr={formik.handleBlur("whatsapp")}
              val={formik.values.whatsapp}
              error={formik.errors.whatsapp}
              touched={formik.touched.whatsapp}
              placeholder="e.g. +251912345678"
              i_id="whatsapp"
            />

            <CustomInput
              type="text"
              label="Telegram Username / Link"
              name="telegram"
              onChng={formik.handleChange("telegram")}
              onBlr={formik.handleBlur("telegram")}
              val={formik.values.telegram}
              error={formik.errors.telegram}
              touched={formik.touched.telegram}
              placeholder="e.g. @green_admin or https://t.me/..."
              i_id="telegram"
            />
          </div>

          <div className="bg-emerald-50/60 p-4 rounded-xl border border-emerald-100 flex items-center justify-between">
            <div>
              <p className="text-sm font-semibold text-emerald-900">Designated Role: Marketplace Admin</p>
              <p className="text-xs text-emerald-700 mt-0.5">Admins manage products, pricing, and assist customers directly.</p>
            </div>
            <span className="px-3 py-1 bg-emerald-600 text-white text-xs font-bold rounded-full uppercase tracking-wider">
              Admin
            </span>
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Creating Admin Account..." : "Create Admin Account"}
            </button>
            <button
              type="button"
              onClick={() => navigate("/superAdmin/adminList")}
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

export default Register;
