import React, { useState, useEffect } from "react";
import { useDispatch, useSelector } from "react-redux";
import {
  getUserById,
  updateUserProfile,
  changePassword,
} from "../../features/UserList/UserListSlice";
import { toast } from "react-toastify";
import { uploadImg } from "../../features/upload/uploadSlice";
import Dropzone from "react-dropzone";
import { AiOutlineUpload } from "react-icons/ai";
import {
  FiUser,
  FiMail,
  FiPhone,
  FiShield,
  FiLock,
  FiCheckCircle,
  FiAlertCircle,
} from "react-icons/fi";
import { FaEye, FaEyeSlash } from "react-icons/fa";

const extractPhotoUrl = (user) => {
  if (!user) return "";
  const pic = user.ProfilePicture || user.profile_picture || user.profilePicture;
  if (Array.isArray(pic) && pic.length > 0) {
    return pic[0]?.secure_url || pic[0]?.url || (typeof pic[0] === "string" ? pic[0] : "");
  }
  if (pic && typeof pic === "object") {
    return pic.secure_url || pic.url || "";
  }
  if (typeof pic === "string") return pic;
  return "";
};

function Profile() {
  const [isEditing, setIsEditing] = useState(false);
  const [isUploading, setIsUploading] = useState(false);
  const [userId, setUserId] = useState("");
  const localUser = JSON.parse(localStorage.getItem("user") || "null");

  const [profileInfo, setProfileInfo] = useState({
    firstname: localUser?.firstname || "",
    lastname: localUser?.lastname || "",
    mobile: localUser?.mobile || "",
    email: localUser?.email || "",
    whatsapp: localUser?.whatsapp || "",
    telegram: localUser?.telegram || "",
    ProfilePicture: [],
  });

  const [previewImage, setPreviewImage] = useState(() => extractPhotoUrl(localUser));

  // Password change state
  const [passwordData, setPasswordData] = useState({
    currentPassword: "",
    newPassword: "",
    confirmPassword: "",
  });
  const [showCurrentPassword, setShowCurrentPassword] = useState(false);
  const [showNewPassword, setShowNewPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [isChangingPassword, setIsChangingPassword] = useState(false);
  const [passwordError, setPasswordError] = useState("");
  const [passwordSuccess, setPasswordSuccess] = useState("");

  const dispatch = useDispatch();

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    const id = user ? user._id || user.id : null;
    setUserId(id);

    if (id) {
      dispatch(getUserById(id));
    }
  }, [dispatch]);

  const { isError, Eachusers } = useSelector((state) => state.userList);
  const userState = Eachusers?.getaUser || Eachusers || localUser || {};

  useEffect(() => {
    if (userState && !isEditing) {
      const photoUrl = extractPhotoUrl(userState) || extractPhotoUrl(localUser);
      setProfileInfo({
        firstname: userState.firstname || localUser?.firstname || "",
        lastname: userState.lastname || localUser?.lastname || "",
        mobile: userState.mobile || localUser?.mobile || "",
        email: userState.email || localUser?.email || "",
        whatsapp: userState.whatsapp || localUser?.whatsapp || "",
        telegram: userState.telegram || localUser?.telegram || "",
        ProfilePicture: photoUrl
          ? [{ secure_url: photoUrl, url: photoUrl, public_id: "" }]
          : [],
      });
      if (photoUrl) {
        setPreviewImage(photoUrl);
      }
    }
  }, [userState, isEditing]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setProfileInfo((prevInfo) => ({ ...prevInfo, [name]: value }));
  };

  const handleEditToggle = async () => {
    const activeId = userState._id || userState.id || userId;
    if (isEditing) {
      try {
        await dispatch(updateUserProfile({ id: activeId, profileInfo })).unwrap();
        toast.success("Profile updated successfully!");

        // Update local storage so that personal info persists
        const currentLocal = JSON.parse(localStorage.getItem("user") || "null");
        if (currentLocal) {
          localStorage.setItem(
            "user",
            JSON.stringify({
              ...currentLocal,
              firstname: profileInfo.firstname,
              lastname: profileInfo.lastname,
              email: profileInfo.email,
              mobile: profileInfo.mobile,
              whatsapp: profileInfo.whatsapp,
              telegram: profileInfo.telegram,
            })
          );
          window.dispatchEvent(new Event("userProfileUpdated"));
        }

        if (activeId) dispatch(getUserById(activeId));
      } catch (err) {
        toast.error("Failed to update profile.");
      }
    }
    setIsEditing(!isEditing);
  };

  const handleImageUpload = async (files) => {
    if (!files || files.length === 0) return;
    const activeId = userState._id || userState.id || userId;
    if (!activeId) {
      toast.error("User ID not found. Please log in again.");
      return;
    }

    setIsUploading(true);
    try {
      const response = await dispatch(uploadImg(files));
      const uploadedImages = response.payload;

      if (!uploadedImages || !uploadedImages.length) {
        toast.warn("No image was uploaded.");
        setIsUploading(false);
        return;
      }

      const uploadedImage = uploadedImages[0];
      const imageUrl = uploadedImage.secure_url || uploadedImage.url;
      const publicId = uploadedImage.public_id || "";

      if (!imageUrl) {
        throw new Error("Invalid image URL returned from upload.");
      }

      const updatedProfilePicture = [
        {
          secure_url: imageUrl,
          url: imageUrl,
          public_id: publicId,
        },
      ];

      // Update backend database permanently
      await dispatch(
        updateUserProfile({
          id: activeId,
          profileInfo: {
            ...profileInfo,
            ProfilePicture: updatedProfilePicture,
          },
        })
      ).unwrap();

      setPreviewImage(imageUrl);
      setProfileInfo((prev) => ({
        ...prev,
        ProfilePicture: updatedProfilePicture,
      }));

      // Update localStorage permanently so photo remains visible across logout/login and page reloads
      const currentLocal = JSON.parse(localStorage.getItem("user") || "null");
      if (currentLocal) {
        const updatedLocal = {
          ...currentLocal,
          ProfilePicture: updatedProfilePicture,
          profile_picture: updatedProfilePicture,
        };
        localStorage.setItem("user", JSON.stringify(updatedLocal));
        window.dispatchEvent(new Event("userProfileUpdated"));
      }

      toast.success("Profile photo updated and saved successfully!");
      if (activeId) dispatch(getUserById(activeId));
    } catch (err) {
      console.error("Failed to update profile photo:", err);
      toast.error(err?.message || "Failed to update profile photo.");
    } finally {
      setIsUploading(false);
    }
  };

  // Password change handlers
  const handlePasswordInputChange = (e) => {
    const { name, value } = e.target;
    setPasswordData((prev) => ({ ...prev, [name]: value }));
    setPasswordError("");
    setPasswordSuccess("");
  };

  const handlePasswordSubmit = async (e) => {
    e.preventDefault();
    setPasswordError("");
    setPasswordSuccess("");

    const { currentPassword, newPassword, confirmPassword } = passwordData;

    if (!currentPassword) {
      setPasswordError("Please enter your current password.");
      return;
    }
    if (!newPassword) {
      setPasswordError("Please enter a new password.");
      return;
    }
    if (newPassword.length < 8) {
      setPasswordError("Password must be at least 8 characters long.");
      return;
    }
    if (!/[a-zA-Z]/.test(newPassword)) {
      setPasswordError("Password must contain at least one letter.");
      return;
    }
    if (!/[0-9]/.test(newPassword)) {
      setPasswordError("Password must contain at least one number.");
      return;
    }
    if (newPassword === currentPassword) {
      setPasswordError("New password must be different from your current password.");
      return;
    }
    if (newPassword !== confirmPassword) {
      setPasswordError("New password and confirmation password do not match.");
      return;
    }

    setIsChangingPassword(true);
    try {
      const res = await dispatch(
        changePassword({
          currentPassword,
          newPassword,
          confirmPassword,
        })
      ).unwrap();

      toast.success(res?.message || "Password changed successfully!");
      setPasswordSuccess("Your password has been changed securely.");
      setPasswordData({
        currentPassword: "",
        newPassword: "",
        confirmPassword: "",
      });
    } catch (err) {
      const msg =
        typeof err === "string"
          ? err
          : err?.message || "Failed to change password. Please check your current password.";
      setPasswordError(msg);
      toast.error(msg);
    } finally {
      setIsChangingPassword(false);
    }
  };

  // Live password validation helpers
  const isLenValid = passwordData.newPassword.length >= 8;
  const hasLetter = /[a-zA-Z]/.test(passwordData.newPassword);
  const hasNumber = /[0-9]/.test(passwordData.newPassword);
  const isMatch =
    passwordData.confirmPassword.length > 0 &&
    passwordData.newPassword === passwordData.confirmPassword;

  return (
    <div className="max-w-5xl mx-auto px-4 py-6 sm:py-10">
      {/* Top Header */}
      <div className="mb-8 pb-4 border-b border-gray-200 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            Account Profile
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Manage your personal credentials, contact details, profile photo, and password security
          </p>
        </div>
        <button
          onClick={handleEditToggle}
          type="button"
          className={`inline-flex items-center justify-center px-6 py-3 rounded-xl text-base font-semibold transition cursor-pointer ${
            isEditing
              ? "bg-emerald-600 hover:bg-emerald-700 text-white shadow-sm"
              : "bg-gray-100 hover:bg-gray-200 text-gray-800"
          }`}
        >
          {isEditing ? "Save Changes" : "Edit Profile"}
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column: Avatar & Quick Info */}
        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100 flex flex-col items-center text-center self-start">
          <div className="relative w-36 h-36 rounded-2xl overflow-hidden border-2 border-emerald-100 shadow-sm bg-gray-50 mb-4 flex items-center justify-center">
            {previewImage ? (
              <img
                className="w-full h-full object-cover"
                src={previewImage}
                alt="Profile"
                onError={(e) => {
                  e.target.onerror = null;
                  e.target.src =
                    "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300&auto=format&fit=crop&q=80";
                }}
              />
            ) : (
              <div className="w-full h-full flex items-center justify-center bg-emerald-800 text-white font-bold text-4xl">
                {(profileInfo.firstname || userState.firstname || "A").charAt(0).toUpperCase()}
              </div>
            )}

            {isUploading && (
              <div className="absolute inset-0 bg-black/50 backdrop-blur-xs flex flex-col items-center justify-center text-white p-2">
                <svg
                  className="animate-spin h-7 w-7 text-white mb-1"
                  xmlns="http://www.w3.org/2000/svg"
                  fill="none"
                  viewBox="0 0 24 24"
                >
                  <circle
                    className="opacity-25"
                    cx="12"
                    cy="12"
                    r="10"
                    stroke="currentColor"
                    strokeWidth="4"
                  ></circle>
                  <path
                    className="opacity-75"
                    fill="currentColor"
                    d="M4 12a8 8 0 018-8v8H4z"
                  ></path>
                </svg>
                <span className="text-xs font-semibold">Uploading...</span>
              </div>
            )}
          </div>

          <h2 className="text-xl font-bold text-gray-900">
            {profileInfo.firstname || userState.firstname || "User"}{" "}
            {profileInfo.lastname || userState.lastname || ""}
          </h2>
          <p className="text-sm text-gray-500 mt-0.5 truncate max-w-full">
            {profileInfo.email || userState.email || ""}
          </p>

          <span className="mt-2.5 inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-full text-xs sm:text-sm font-semibold bg-emerald-50 text-emerald-700 capitalize">
            <FiShield className="text-sm" /> {userState.role || "Administrator"}
          </span>

          <div className="w-full mt-6 pt-6 border-t border-gray-100">
            <label className="block text-sm font-semibold text-gray-700 mb-2">
              Update Profile Photo
            </label>
            <Dropzone
              onDrop={(acceptedFiles) => handleImageUpload(acceptedFiles)}
              accept={{ "image/*": [".jpeg", ".jpg", ".png", ".webp", ".gif"] }}
              maxFiles={1}
              disabled={isUploading}
            >
              {({ getRootProps, getInputProps, isDragActive }) => (
                <div
                  {...getRootProps()}
                  className={`flex flex-col items-center justify-center p-4 border-2 border-dashed rounded-xl cursor-pointer transition ${
                    isDragActive
                      ? "border-emerald-500 bg-emerald-50/50"
                      : "border-gray-200 hover:border-emerald-500 bg-gray-50/50 hover:bg-gray-50"
                  } ${isUploading ? "opacity-50 cursor-not-allowed" : ""}`}
                >
                  <input {...getInputProps()} />
                  <AiOutlineUpload size={28} className="text-emerald-600 mb-1" />
                  <p className="text-sm text-gray-700 font-medium">
                    {isUploading ? "Uploading photo..." : "Click or drag image here"}
                  </p>
                  <span className="text-xs text-gray-400 mt-1">PNG, JPG, WEBP up to 15MB</span>
                </div>
              )}
            </Dropzone>
          </div>
        </div>

        {/* Right Column: Details & Change Password */}
        <div className="lg:col-span-2 space-y-6">
          {/* Card 1: Personal Information */}
          <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
            <h3 className="text-lg sm:text-xl font-bold text-gray-900 mb-4 pb-3 border-b border-gray-100 flex items-center gap-2">
              <FiUser className="text-emerald-600" /> Personal Information
            </h3>

            <div className="space-y-5">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    First Name
                  </label>
                  <input
                    type="text"
                    name="firstname"
                    value={profileInfo.firstname}
                    onChange={handleChange}
                    readOnly={!isEditing}
                    className={`w-full px-4 py-3 rounded-xl border text-base text-gray-800 transition min-h-[48px] ${
                      isEditing
                        ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                        : "bg-gray-50 border-gray-200 text-gray-600"
                    } focus:outline-none`}
                  />
                </div>

                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    Last Name
                  </label>
                  <input
                    type="text"
                    name="lastname"
                    value={profileInfo.lastname}
                    onChange={handleChange}
                    readOnly={!isEditing}
                    className={`w-full px-4 py-3 rounded-xl border text-base text-gray-800 transition min-h-[48px] ${
                      isEditing
                        ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                        : "bg-gray-50 border-gray-200 text-gray-600"
                    } focus:outline-none`}
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    Email Address
                  </label>
                  <input
                    type="email"
                    name="email"
                    value={profileInfo.email}
                    onChange={handleChange}
                    readOnly={!isEditing}
                    className={`w-full px-4 py-3 rounded-xl border text-base text-gray-800 transition min-h-[48px] ${
                      isEditing
                        ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                        : "bg-gray-50 border-gray-200 text-gray-600"
                    } focus:outline-none`}
                  />
                </div>

                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    Phone Number
                  </label>
                  <input
                    type="text"
                    name="mobile"
                    value={profileInfo.mobile}
                    onChange={handleChange}
                    readOnly={!isEditing}
                    className={`w-full px-4 py-3 rounded-xl border text-base text-gray-800 transition min-h-[48px] ${
                      isEditing
                        ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                        : "bg-gray-50 border-gray-200 text-gray-600"
                    } focus:outline-none`}
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    WhatsApp Contact Number
                  </label>
                  <input
                    type="text"
                    name="whatsapp"
                    placeholder="e.g. +251912345678"
                    value={profileInfo.whatsapp}
                    onChange={handleChange}
                    readOnly={!isEditing}
                    className={`w-full px-4 py-3 rounded-xl border text-base text-gray-800 transition min-h-[48px] ${
                      isEditing
                        ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                        : "bg-gray-50 border-gray-200 text-gray-600"
                    } focus:outline-none`}
                  />
                  <span className="text-xs text-gray-400 mt-1 block">
                    Shown on your published product cards for WhatsApp customer inquiries
                  </span>
                </div>

                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    Telegram Username / Link
                  </label>
                  <input
                    type="text"
                    name="telegram"
                    placeholder="e.g. @green_admin or https://t.me/..."
                    value={profileInfo.telegram}
                    onChange={handleChange}
                    readOnly={!isEditing}
                    className={`w-full px-4 py-3 rounded-xl border text-base text-gray-800 transition min-h-[48px] ${
                      isEditing
                        ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                        : "bg-gray-50 border-gray-200 text-gray-600"
                    } focus:outline-none`}
                  />
                  <span className="text-xs text-gray-400 mt-1 block">
                    Allows customer buyers to contact you directly on Telegram
                  </span>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 pt-2">
                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    User ID
                  </label>
                  <input
                    type="text"
                    value={userState._id || userId || ""}
                    readOnly
                    disabled
                    className="w-full px-4 py-3 rounded-xl border border-gray-200 bg-gray-50 text-gray-400 text-sm cursor-not-allowed min-h-[48px]"
                  />
                </div>

                <div>
                  <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                    Role System Tier
                  </label>
                  <input
                    type="text"
                    value={userState.role || ""}
                    readOnly
                    disabled
                    className="w-full px-4 py-3 rounded-xl border border-gray-200 bg-gray-50 text-gray-400 text-sm cursor-not-allowed uppercase font-semibold min-h-[48px]"
                  />
                </div>
              </div>

              {isEditing && (
                <div className="pt-2 flex justify-end">
                  <button
                    type="button"
                    onClick={handleEditToggle}
                    className="w-full sm:w-auto inline-flex items-center justify-center px-6 py-3 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition cursor-pointer"
                  >
                    Save Profile Changes
                  </button>
                </div>
              )}
            </div>
          </div>

          {/* Card 2: Security & Change Password */}
          <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
            <div className="mb-6 pb-4 border-b border-gray-100">
              <h3 className="text-lg sm:text-xl font-bold text-gray-900 flex items-center gap-2">
                <FiLock className="text-emerald-600" /> Change Password
              </h3>
              <p className="text-sm text-gray-500 mt-1">
                Ensure your account is protected with a secure password containing letters and numbers
              </p>
            </div>

            {passwordError && (
              <div className="mb-5 p-3.5 rounded-xl bg-red-50 border border-red-200 flex items-center gap-2.5 text-red-700 text-sm font-medium">
                <FiAlertCircle className="w-5 h-5 flex-shrink-0 text-red-500" />
                <span>{passwordError}</span>
              </div>
            )}

            {passwordSuccess && (
              <div className="mb-5 p-3.5 rounded-xl bg-emerald-50 border border-emerald-200 flex items-center gap-2.5 text-emerald-800 text-sm font-medium">
                <FiCheckCircle className="w-5 h-5 flex-shrink-0 text-emerald-600" />
                <span>{passwordSuccess}</span>
              </div>
            )}

            <form onSubmit={handlePasswordSubmit} className="space-y-4.5">
              {/* Current Password */}
              <div>
                <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                  Current Password <span className="text-red-500">*</span>
                </label>
                <div className="relative w-full">
                  <input
                    type={showCurrentPassword ? "text" : "password"}
                    name="currentPassword"
                    value={passwordData.currentPassword}
                    onChange={handlePasswordInputChange}
                    placeholder="Enter your current password"
                    className="w-full px-4 py-3 pr-12 rounded-xl border border-gray-300 text-base text-gray-900 transition bg-white placeholder-gray-400 min-h-[48px] focus:outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                    required
                  />
                  <button
                    type="button"
                    onClick={() => setShowCurrentPassword((prev) => !prev)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-emerald-700 p-1.5 transition-colors focus:outline-none cursor-pointer"
                    aria-label={showCurrentPassword ? "Hide password" : "Show password"}
                    tabIndex={-1}
                  >
                    {showCurrentPassword ? (
                      <FaEyeSlash className="w-5 h-5" />
                    ) : (
                      <FaEye className="w-5 h-5" />
                    )}
                  </button>
                </div>
              </div>

              {/* New Password */}
              <div>
                <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                  New Password <span className="text-red-500">*</span>
                </label>
                <div className="relative w-full">
                  <input
                    type={showNewPassword ? "text" : "password"}
                    name="newPassword"
                    value={passwordData.newPassword}
                    onChange={handlePasswordInputChange}
                    placeholder="Enter new password (min. 8 characters, letters & numbers)"
                    className="w-full px-4 py-3 pr-12 rounded-xl border border-gray-300 text-base text-gray-900 transition bg-white placeholder-gray-400 min-h-[48px] focus:outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                    required
                  />
                  <button
                    type="button"
                    onClick={() => setShowNewPassword((prev) => !prev)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-emerald-700 p-1.5 transition-colors focus:outline-none cursor-pointer"
                    aria-label={showNewPassword ? "Hide password" : "Show password"}
                    tabIndex={-1}
                  >
                    {showNewPassword ? (
                      <FaEyeSlash className="w-5 h-5" />
                    ) : (
                      <FaEye className="w-5 h-5" />
                    )}
                  </button>
                </div>
              </div>

              {/* Confirm New Password */}
              <div>
                <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-1.5">
                  Confirm New Password <span className="text-red-500">*</span>
                </label>
                <div className="relative w-full">
                  <input
                    type={showConfirmPassword ? "text" : "password"}
                    name="confirmPassword"
                    value={passwordData.confirmPassword}
                    onChange={handlePasswordInputChange}
                    placeholder="Re-enter your new password"
                    className="w-full px-4 py-3 pr-12 rounded-xl border border-gray-300 text-base text-gray-900 transition bg-white placeholder-gray-400 min-h-[48px] focus:outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                    required
                  />
                  <button
                    type="button"
                    onClick={() => setShowConfirmPassword((prev) => !prev)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-emerald-700 p-1.5 transition-colors focus:outline-none cursor-pointer"
                    aria-label={showConfirmPassword ? "Hide password" : "Show password"}
                    tabIndex={-1}
                  >
                    {showConfirmPassword ? (
                      <FaEyeSlash className="w-5 h-5" />
                    ) : (
                      <FaEye className="w-5 h-5" />
                    )}
                  </button>
                </div>
              </div>

              {/* Password Requirements Checklist */}
              {passwordData.newPassword.length > 0 && (
                <div className="p-3.5 rounded-xl bg-gray-50 border border-gray-200/80 text-xs sm:text-sm space-y-1.5">
                  <p className="font-semibold text-gray-700 mb-1">Password Requirements:</p>
                  <div className="flex items-center gap-2">
                    <span className={isLenValid ? "text-emerald-600 font-bold" : "text-gray-400"}>
                      {isLenValid ? "✓" : "○"}
                    </span>
                    <span className={isLenValid ? "text-emerald-800" : "text-gray-600"}>
                      At least 8 characters
                    </span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className={hasLetter ? "text-emerald-600 font-bold" : "text-gray-400"}>
                      {hasLetter ? "✓" : "○"}
                    </span>
                    <span className={hasLetter ? "text-emerald-800" : "text-gray-600"}>
                      At least one letter (a-z, A-Z)
                    </span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className={hasNumber ? "text-emerald-600 font-bold" : "text-gray-400"}>
                      {hasNumber ? "✓" : "○"}
                    </span>
                    <span className={hasNumber ? "text-emerald-800" : "text-gray-600"}>
                      At least one number (0-9)
                    </span>
                  </div>
                  {passwordData.confirmPassword.length > 0 && (
                    <div className="flex items-center gap-2">
                      <span className={isMatch ? "text-emerald-600 font-bold" : "text-red-500 font-bold"}>
                        {isMatch ? "✓" : "✕"}
                      </span>
                      <span className={isMatch ? "text-emerald-800" : "text-red-600 font-medium"}>
                        {isMatch ? "Passwords match" : "Passwords do not match"}
                      </span>
                    </div>
                  )}
                </div>
              )}

              {/* Submit Button */}
              <div className="pt-2 flex justify-end">
                <button
                  type="submit"
                  disabled={isChangingPassword}
                  className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-60 disabled:cursor-not-allowed cursor-pointer"
                >
                  {isChangingPassword ? (
                    <>
                      <svg
                        className="animate-spin h-5 w-5 text-white"
                        xmlns="http://www.w3.org/2000/svg"
                        fill="none"
                        viewBox="0 0 24 24"
                      >
                        <circle
                          className="opacity-25"
                          cx="12"
                          cy="12"
                          r="10"
                          stroke="currentColor"
                          strokeWidth="4"
                        ></circle>
                        <path
                          className="opacity-75"
                          fill="currentColor"
                          d="M4 12a8 8 0 018-8v8H4z"
                        ></path>
                      </svg>
                      Updating Password...
                    </>
                  ) : (
                    "Save Password"
                  )}
                </button>
              </div>
            </form>
          </div>
        </div>
      </div>
    </div>
  );
}

export default Profile;
