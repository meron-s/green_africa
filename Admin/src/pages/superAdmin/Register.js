import React, { useEffect } from "react";
import CustomInput from "../../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import { registerUser, resetState } from "../../features/Register/registerslice";
import { FaUserPlus } from "react-icons/fa";
import { AiOutlineArrowLeft, AiOutlineInfoCircle } from "react-icons/ai";

const schema = yup.object().shape({
  firstname: yup.string().trim().required("First Name is required"),
  lastname: yup.string().trim().required("Last Name is required"),
  email: yup.string().email("Invalid email address").required("Email is required"),
  mobile: yup
    .string()
    .matches(/^[0-9]{10}$/, "Mobile number must be 10 digits")
    .required("Mobile number is required"),
  role: yup
    .string()
    .oneOf(
      ["superAdmin", "admin", "merchant", "user"],
      "Invalid role selected"
    )
    .required("Role is required"),
});

const Register = () => {
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const { isSuccess, isError, errorMessage, isLoading } = useSelector((state) => state.register);

  useEffect(() => {
    if (isSuccess) {
      toast.success("Registration Successful! Please verify email.");
      navigate("/superAdmin/message");
      dispatch(resetState());
    }
    if (isError) {
      toast.error(errorMessage || "Something Went Wrong!");
      dispatch(resetState());
    }
  }, [isSuccess, isError, errorMessage, navigate, dispatch]);

  const formik = useFormik({
    initialValues: {
      firstname: "",
      lastname: "",
      email: "",
      mobile: "",
      role: "",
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
            Register New User
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Provision permissions for Super Admin, Operations Admin, Merchant Vendor, or Customer
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate("/superAdmin/merchantList")}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Users
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <FaUserPlus />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">User Account Information</h2>
            <p className="text-sm text-gray-500">All fields are required to initialize the user's role and credentials</p>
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
              placeholder="e.g. user@greenafricafarm.com"
              i_id="email"
            />

            <CustomInput
              type="tel"
              label="Mobile Number (10 digits)"
              name="mobile"
              onChng={formik.handleChange("mobile")}
              onBlr={formik.handleBlur("mobile")}
              val={formik.values.mobile}
              error={formik.errors.mobile}
              touched={formik.touched.mobile}
              placeholder="e.g. 0912345678"
              i_id="mobile"
            />
          </div>

          <div>
            <label htmlFor="role" className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
              Account Role <span className="text-red-500">*</span>
            </label>
            <select
              id="role"
              name="role"
              onChange={formik.handleChange}
              onBlur={formik.handleBlur}
              value={formik.values.role}
              className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] ${
                formik.touched.role && formik.errors.role
                  ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                  : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
              } focus:outline-none focus:ring-2`}
            >
              <option value="">Select a role</option>
              <option value="superAdmin">Super Admin (Full System Access)</option>
              <option value="admin">Admin (Staff / Operations)</option>
              <option value="merchant">Merchant (Vendor / Supplier)</option>
              <option value="user">User (Customer / Farmer)</option>
            </select>
            {formik.touched.role && formik.errors.role && (
              <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                <AiOutlineInfoCircle /> {formik.errors.role}
              </p>
            )}
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Creating Account..." : "Register User"}
            </button>
            <button
              type="button"
              onClick={() => navigate("/superAdmin/merchantList")}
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
