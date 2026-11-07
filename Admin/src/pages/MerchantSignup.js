import React, { useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import { registerUser, resetState } from "../features/Register/registerslice";

const schema = yup.object().shape({
  firstname: yup.string().required("First Name is Required"),
  lastname: yup.string().required("Last Name is Required"),
  email: yup.string().email("Invalid email address").required("Email is Required"),
  mobile: yup
    .string()
    .matches(/^[0-9]{10}$/, "Phone number must be 10 digits")
    .required("Phone number is required"),
  storeName: yup.string().required("Store/Farm name is required"),
});

const MerchantSignup = () => {
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const { isSuccess, isError, errorMessage, isLoading } = useSelector((state) => state.register);

  useEffect(() => {
    if (isSuccess) {
      toast.success("Registration Successful! Please verify your email to start selling.");
      setTimeout(() => {
        navigate("/");
      }, 2000);
      dispatch(resetState());
    }
    if (isError) {
      toast.error(errorMessage || "Registration failed. Please try again.");
      dispatch(resetState());
    }
  }, [isSuccess, isError, errorMessage, navigate, dispatch]);

  const formik = useFormik({
    initialValues: {
      firstname: "",
      lastname: "",
      email: "",
      mobile: "",
      storeName: "",
      role: "merchant",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      dispatch(registerUser({ ...values, role: "merchant" }));
    },
  });

  return (
    <>
      {/* Import Fonts */}
      <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,400;9..144,500;9..144,600&family=Inter:wght@400;500;600&display=swap" rel="stylesheet" />
      
      <div className="relative w-full min-h-screen flex items-center justify-center p-4 sm:p-6 md:p-10 bg-white overflow-hidden" style={{ fontFamily: "'Inter', sans-serif" }}>
        {/* Dot Field Background */}
        <div className="absolute inset-0 opacity-[0.035]" style={{ backgroundImage: 'radial-gradient(#181712 1px, transparent 1px)', backgroundSize: '28px 28px' }}></div>
        
        {/* Organic Green Blob - Top Left */}
        <div className="absolute -top-[18%] -left-[14%] w-[620px] h-[620px] bg-[#2F6B3A] opacity-95 pointer-events-none" style={{ borderRadius: '42% 58% 65% 35% / 45% 40% 60% 55%' }}>
          <div className="absolute inset-0 bg-[#E4EFDD] opacity-35" style={{ borderRadius: 'inherit', transform: 'scale(0.7) translate(10%, 12%)' }}></div>
        </div>
        
        {/* Organic Orange Blob - Bottom Right */}
        <div className="absolute -bottom-[20%] -right-[12%] w-[560px] h-[560px] bg-[#1B4332] opacity-95 pointer-events-none" style={{ borderRadius: '60% 40% 35% 65% / 55% 65% 35% 45%' }}>
          <div className="absolute inset-0 bg-[#E8F5EF] opacity-35" style={{ borderRadius: 'inherit', transform: 'scale(0.68) translate(-8%, -10%)' }}></div>
        </div>

        {/* Decorative Vein Lines */}
        <svg className="absolute opacity-[0.08] pointer-events-none" width="500" height="500" style={{ top: '6%', left: '4%' }} viewBox="0 0 500 500">
          <path d="M20,20 Q150,80 180,220 Q200,320 320,360" stroke="#181712" strokeWidth="1" fill="none" />
          <path d="M60,60 Q120,140 100,240" stroke="#181712" strokeWidth="1" fill="none" />
        </svg>

        {/* Signup Card */}
        <div className="relative z-10 w-full max-w-2xl bg-white border border-[rgba(24,23,18,0.12)] rounded-[20px] shadow-[0_30px_60px_-20px_rgba(24,23,18,0.18)] px-5 py-7 sm:px-8 sm:py-9 md:px-12 md:py-11">
          {/* Brand */}
          <div className="flex items-center gap-2.5 mb-7">
            <div className="relative w-[34px] h-[34px] rounded-[9px] bg-[#2F6B3A] flex-shrink-0">
              <div className="absolute left-1/2 top-1/2 w-[14px] h-[14px] bg-[#1B4332] rounded-[50%_50%_50%_0] transform -translate-x-1/2 -translate-y-[58%] rotate-[-45deg]"></div>
            </div>
            <div className="text-[19px] font-semibold" style={{ fontFamily: "'Fraunces', serif", letterSpacing: '-0.01em' }}>Green Africa Farm</div>
          </div>

          {/* Title */}
          <h1 className="text-[30px] font-medium leading-[1.15] mb-2" style={{ fontFamily: "'Fraunces', serif", letterSpacing: '-0.01em', color: '#181712' }}>Become a Merchant</h1>
          <p className="text-[14.5px] mb-7 text-[rgba(24,23,18,0.6)]">Start selling your products online today. It's free to get started!</p>

          {/* Form */}
          <form onSubmit={formik.handleSubmit} className="space-y-4">
            {/* Name Fields */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {/* First Name */}
              <div>
                <label htmlFor="firstname" className="block text-[13px] font-medium mb-1.5 text-[rgba(24,23,18,0.75)]">First Name *</label>
                <input
                  type="text"
                  id="firstname"
                  name="firstname"
                  placeholder="John"
                  onChange={formik.handleChange}
                  onBlur={formik.handleBlur}
                  value={formik.values.firstname}
                  className="w-full h-[44px] border border-[rgba(24,23,18,0.12)] rounded-[10px] px-3.5 text-[14.5px] bg-[#FDFDFB] text-[#181712] transition-all focus:outline-none focus:border-[#2F6B3A] focus:shadow-[0_0_0_3px_#E4EFDD] placeholder-[rgba(24,23,18,0.35)]"
                />
                {formik.touched.firstname && formik.errors.firstname && (
                  <p className="text-red-500 text-[13px] mt-1.5">{formik.errors.firstname}</p>
                )}
              </div>

              {/* Last Name */}
              <div>
                <label htmlFor="lastname" className="block text-[13px] font-medium mb-1.5 text-[rgba(24,23,18,0.75)]">Last Name *</label>
                <input
                  type="text"
                  id="lastname"
                  name="lastname"
                  placeholder="Doe"
                  onChange={formik.handleChange}
                  onBlur={formik.handleBlur}
                  value={formik.values.lastname}
                  className="w-full h-[44px] border border-[rgba(24,23,18,0.12)] rounded-[10px] px-3.5 text-[14.5px] bg-[#FDFDFB] text-[#181712] transition-all focus:outline-none focus:border-[#2F6B3A] focus:shadow-[0_0_0_3px_#E4EFDD] placeholder-[rgba(24,23,18,0.35)]"
                />
                {formik.touched.lastname && formik.errors.lastname && (
                  <p className="text-red-500 text-[13px] mt-1.5">{formik.errors.lastname}</p>
                )}
              </div>
            </div>

            {/* Email */}
            <div>
              <label htmlFor="email" className="block text-[13px] font-medium mb-1.5 text-[rgba(24,23,18,0.75)]">Email Address *</label>
              <input
                type="email"
                id="email"
                name="email"
                placeholder="john.doe@example.com"
                onChange={formik.handleChange}
                onBlur={formik.handleBlur}
                value={formik.values.email}
                className="w-full h-[44px] border border-[rgba(24,23,18,0.12)] rounded-[10px] px-3.5 text-[14.5px] bg-[#FDFDFB] text-[#181712] transition-all focus:outline-none focus:border-[#2F6B3A] focus:shadow-[0_0_0_3px_#E4EFDD] placeholder-[rgba(24,23,18,0.35)]"
              />
              {formik.touched.email && formik.errors.email && (
                <p className="text-red-500 text-[13px] mt-1.5">{formik.errors.email}</p>
              )}
            </div>

            {/* Phone */}
            <div>
              <label htmlFor="mobile" className="block text-[13px] font-medium mb-1.5 text-[rgba(24,23,18,0.75)]">Phone Number *</label>
              <input
                type="tel"
                id="mobile"
                name="mobile"
                placeholder="1234567890"
                onChange={formik.handleChange}
                onBlur={formik.handleBlur}
                value={formik.values.mobile}
                className="w-full h-[44px] border border-[rgba(24,23,18,0.12)] rounded-[10px] px-3.5 text-[14.5px] bg-[#FDFDFB] text-[#181712] transition-all focus:outline-none focus:border-[#2F6B3A] focus:shadow-[0_0_0_3px_#E4EFDD] placeholder-[rgba(24,23,18,0.35)]"
              />
              {formik.touched.mobile && formik.errors.mobile && (
                <p className="text-red-500 text-[13px] mt-1.5">{formik.errors.mobile}</p>
              )}
            </div>

            {/* Store Name */}
            <div>
              <label htmlFor="storeName" className="block text-[13px] font-medium mb-1.5 text-[rgba(24,23,18,0.75)]">Store/Farm Name *</label>
              <input
                type="text"
                id="storeName"
                name="storeName"
                placeholder="Green Valley Farms"
                onChange={formik.handleChange}
                onBlur={formik.handleBlur}
                value={formik.values.storeName}
                className="w-full h-[44px] border border-[rgba(24,23,18,0.12)] rounded-[10px] px-3.5 text-[14.5px] bg-[#FDFDFB] text-[#181712] transition-all focus:outline-none focus:border-[#2F6B3A] focus:shadow-[0_0_0_3px_#E4EFDD] placeholder-[rgba(24,23,18,0.35)]"
              />
              {formik.touched.storeName && formik.errors.storeName && (
                <p className="text-red-500 text-[13px] mt-1.5">{formik.errors.storeName}</p>
              )}
            </div>

            {/* Info Banner */}
            <div className="bg-[#E4EFDD] border border-[#2F6B3A]/20 rounded-[10px] p-4">
              <div className="flex items-start gap-3">
                <div className="flex-shrink-0 mt-0.5">
                  <svg className="w-5 h-5 text-[#2F6B3A]" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                </div>
                <div>
                  <h4 className="text-[13px] font-semibold text-[#1F4A28] mb-1">Your account will be activated immediately!</h4>
                  <p className="text-[13px] text-[rgba(24,23,18,0.65)]">
                    Once registered, you can start adding products and managing your store right away. No waiting for approval.
                  </p>
                </div>
              </div>
            </div>

            {/* Submit Button */}
            <button
              type="submit"
              disabled={isLoading}
              className={`w-full h-[46px] rounded-[10px] text-white text-[15px] font-semibold transition-all ${
                isLoading
                  ? "bg-[#2D6A4F] cursor-not-allowed"
                  : "bg-[#1B4332] hover:bg-[#2D6A4F] hover:-translate-y-px active:translate-y-0"
              }`}
            >
              {isLoading ? (
                <div className="flex items-center justify-center gap-2">
                  <svg className="animate-spin h-5 w-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  <span>Creating Your Account...</span>
                </div>
              ) : (
                "Create Merchant Account"
              )}
            </button>

            {/* Login Link */}
            <p className="text-center text-[14px] text-[rgba(24,23,18,0.65)]">
              Already have an account?{' '}
              <button
                type="button"
                onClick={() => navigate('/login')}
                className="text-[#1F4A28] font-semibold hover:underline"
              >
                Login here
              </button>
            </p>

            {/* Back to Home */}
            <div className="text-center pt-2">
              <button
                type="button"
                onClick={() => navigate('/')}
                className="text-[13px] text-[rgba(24,23,18,0.5)] hover:text-[#181712] transition-colors"
              >
                ← Back to Home
              </button>
            </div>
          </form>
        </div>
      </div>
    </>
  );
};

export default MerchantSignup;
