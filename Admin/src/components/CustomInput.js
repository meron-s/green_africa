import React, { useState } from "react";
import { FaEye, FaEyeSlash } from "react-icons/fa";

const CustomInput = (props) => {
  const {
    type = "text",
    label,
    i_id,
    id,
    i_class = "",
    className = "",
    name,
    val,
    value,
    onChng,
    onChange,
    onBlr,
    onBlur,
    error,
    touched,
    disabled,
    placeholder,
    required,
  } = props;

  const [showPassword, setShowPassword] = useState(false);
  const isPasswordField = type === "password";
  const effectiveType = isPasswordField ? (showPassword ? "text" : "password") : type;

  const inputId = i_id || id || name || (label ? label.toLowerCase().replace(/\s+/g, "-") : undefined);
  const inputValue = val !== undefined ? val : value !== undefined ? value : "";
  const handleChange = onChng || onChange;
  const handleBlur = onBlr || onBlur;
  const inputPlaceholder = placeholder !== undefined ? placeholder : label ? `Enter ${label.toLowerCase()}` : "";

  const inputControlledProps = handleChange
    ? { value: inputValue, onChange: handleChange }
    : val !== undefined || value !== undefined
    ? { value: inputValue, readOnly: true }
    : {};

  return (
    <div className="w-full">
      {label && (
        <label
          htmlFor={inputId}
          className="block text-base sm:text-lg font-semibold text-gray-800 mb-2"
        >
          {label} {required && <span className="text-red-500">*</span>}
        </label>
      )}
      <div className="relative w-full">
        <input
          type={effectiveType}
          className={`w-full px-4.5 py-3.5 ${isPasswordField ? "pr-12" : ""} rounded-xl border text-base sm:text-lg text-gray-900 transition bg-white placeholder-gray-400 min-h-[52px] ${
            touched && error
              ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
              : "border-gray-300 focus:border-emerald-600 focus:ring-emerald-600/20"
          } focus:outline-none focus:ring-2 disabled:bg-gray-50 disabled:text-gray-400 disabled:cursor-not-allowed ${i_class} ${className}`}
          id={inputId}
          placeholder={inputPlaceholder}
          name={name}
          {...inputControlledProps}
          onBlur={handleBlur}
          disabled={disabled}
          required={required}
        />
        {isPasswordField && (
          <button
            type="button"
            onClick={() => setShowPassword((prev) => !prev)}
            className="absolute right-3.5 top-1/2 -translate-y-1/2 text-gray-400 hover:text-emerald-700 transition-colors p-1.5 focus:outline-none cursor-pointer z-10"
            aria-label={showPassword ? "Hide password" : "Show password"}
            title={showPassword ? "Hide password" : "Show password"}
            tabIndex={-1}
          >
            {showPassword ? <FaEyeSlash className="w-5 h-5" /> : <FaEye className="w-5 h-5" />}
          </button>
        )}
      </div>
      {touched && error && (
        <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
          <svg className="w-4 h-4 flex-shrink-0" fill="currentColor" viewBox="0 0 20 20">
            <path fillRule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7 4a1 1 0 11-2 0 1 1 0 012 0zm-1-9a1 1 0 00-1 1v4a1 1 0 102 0V6a1 1 0 00-1-1z" clipRule="evenodd" />
          </svg>
          {error}
        </p>
      )}
    </div>
  );
};

export default CustomInput;
