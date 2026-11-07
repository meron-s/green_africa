import React from "react";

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
      <input
        type={type}
        className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-900 transition bg-white placeholder-gray-400 min-h-[52px] ${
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
