import React, { useState, useEffect } from "react";
import { useDispatch, useSelector } from "react-redux";
import {
  getUserById,
  updateUserProfile,
} from "../../features/UserList/UserListSlice";
import { toast } from "react-toastify";
import { uploadImg } from "../../features/upload/uploadSlice";
import Dropzone from "react-dropzone";
import { AiOutlineUpload } from "react-icons/ai";
import { FiUser, FiMail, FiPhone, FiShield, FiKey } from "react-icons/fi";
import CustomInput from "../../components/CustomInput";

function Profile() {
  const [isEditing, setIsEditing] = useState(false);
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
  const [previewImage, setPreviewImage] = useState("");
  const dispatch = useDispatch();

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    const id = user ? (user._id || user.id) : null;
    setUserId(id);

    if (id) {
      dispatch(getUserById(id));
    }
  }, [dispatch]);

  const { isError, Eachusers } = useSelector(
    (state) => state.userList
  );
  const userState = Eachusers?.getaUser || Eachusers || localUser || {};

  useEffect(() => {
    if (userState && !isEditing) {
      setProfileInfo({
        firstname: userState.firstname || localUser?.firstname || "",
        lastname: userState.lastname || localUser?.lastname || "",
        mobile: userState.mobile || localUser?.mobile || "",
        email: userState.email || localUser?.email || "",
        whatsapp: userState.whatsapp || localUser?.whatsapp || "",
        telegram: userState.telegram || localUser?.telegram || "",
        ProfilePicture: userState.ProfilePicture
          ? [{
              secure_url: userState.ProfilePicture[0]?.secure_url,
              public_id: userState.ProfilePicture[0]?.public_id,
            }]
          : [],
      });
      setPreviewImage(userState.ProfilePicture?.[0]?.secure_url ?? "");
    }
  }, [userState, isEditing]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setProfileInfo((prevInfo) => ({ ...prevInfo, [name]: value }));
  };

  const handleEditToggle = () => {
    const activeId = userState._id || userState.id || userId;
    if (isEditing) {
      dispatch(updateUserProfile({ id: activeId, profileInfo }))
        .then(() => {
          toast.success("Profile updated successfully!");
          if (activeId) dispatch(getUserById(activeId));
        })
        .catch(() => toast.error("Failed to update profile."));
    }
    setIsEditing(!isEditing);
  };

  const handleImageUpload = (files) => {
    const activeId = userState._id || userState.id || userId;
    dispatch(uploadImg(files))
      .then((response) => {
        const uploadedImages = response.payload;
        if (uploadedImages?.length) {
          const updatedProfilePicture = {
            secure_url: uploadedImages[0].secure_url,
            public_id: uploadedImages[0].public_id,
          };

          dispatch(
            updateUserProfile({
              id: activeId,
              profileInfo: {
                ...profileInfo,
                ProfilePicture: updatedProfilePicture,
              },
            })
          )
            .then(() => {
              toast.success("Profile picture updated successfully!");
              if (activeId) dispatch(getUserById(activeId));
            })
            .catch(() => {
              toast.error("Failed to update profile picture.");
            });

          setPreviewImage(uploadedImages[0].secure_url);
        } else {
          toast.warn("No images were uploaded.");
        }
      })
      .catch(() => {
        toast.error("Error uploading image.");
      });
  };

  useEffect(() => {
    if (isError) {
      toast.error("An error occurred while fetching or updating data.");
    }
  }, [isError]);

  return (
    <div className="max-w-4xl mx-auto px-4 py-6 sm:py-10">
      <div className="mb-6 pb-4 border-b border-gray-200 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            Account Profile
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Manage your personal credentials, contact information, and avatar
          </p>
        </div>
        <button
          onClick={handleEditToggle}
          type="button"
          className={`inline-flex items-center justify-center px-6 py-3 rounded-xl text-base font-semibold transition ${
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
        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100 flex flex-col items-center text-center">
          <div className="relative w-36 h-36 rounded-2xl overflow-hidden border-2 border-emerald-100 shadow-sm bg-gray-50 mb-4">
            <img
              className="w-full h-full object-cover"
              src={
                previewImage ||
                "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300&auto=format&fit=crop&q=80"
              }
              alt="Profile"
              onError={(e) => {
                e.target.onerror = null;
                e.target.src =
                  "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300&auto=format&fit=crop&q=80";
              }}
            />
          </div>

          <h2 className="text-xl font-bold text-gray-900">
            {profileInfo.firstname || userState.firstname || "User"}{" "}
            {profileInfo.lastname || userState.lastname || ""}
          </h2>
          <span className="mt-1.5 inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-full text-xs sm:text-sm font-semibold bg-emerald-50 text-emerald-700 capitalize">
            <FiShield className="text-sm" /> {userState.role || "Administrator"}
          </span>

          <div className="w-full mt-6 pt-6 border-t border-gray-100">
            <label className="block text-sm font-semibold text-gray-700 mb-2">
              Update Profile Photo
            </label>
            <Dropzone onDrop={(acceptedFiles) => handleImageUpload(acceptedFiles)}>
              {({ getRootProps, getInputProps }) => (
                <div
                  {...getRootProps()}
                  className="flex flex-col items-center justify-center p-4 border-2 border-dashed border-gray-200 rounded-xl hover:border-emerald-500 bg-gray-50/50 hover:bg-gray-50 cursor-pointer transition"
                >
                  <input {...getInputProps()} />
                  <AiOutlineUpload size={28} className="text-emerald-600 mb-1" />
                  <p className="text-sm text-gray-700 font-medium">Click or drag image here</p>
                </div>
              )}
            </Dropzone>
          </div>
        </div>

        {/* Right Column: Details Form */}
        <div className="lg:col-span-2 bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          <h3 className="text-lg sm:text-xl font-bold text-gray-900 mb-4 pb-3 border-b border-gray-100">
            Personal Information
          </h3>

          <div className="space-y-5">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">First Name</label>
                <input
                  type="text"
                  name="firstname"
                  value={profileInfo.firstname}
                  onChange={handleChange}
                  readOnly={!isEditing}
                  className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition min-h-[52px] ${
                    isEditing
                      ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                      : "bg-gray-50 border-gray-200 text-gray-500"
                  } focus:outline-none`}
                />
              </div>

              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">Last Name</label>
                <input
                  type="text"
                  name="lastname"
                  value={profileInfo.lastname}
                  onChange={handleChange}
                  readOnly={!isEditing}
                  className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition min-h-[52px] ${
                    isEditing
                      ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                      : "bg-gray-50 border-gray-200 text-gray-500"
                  } focus:outline-none`}
                />
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">Email Address</label>
                <input
                  type="email"
                  name="email"
                  value={profileInfo.email}
                  onChange={handleChange}
                  readOnly={!isEditing}
                  className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition min-h-[52px] ${
                    isEditing
                      ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                      : "bg-gray-50 border-gray-200 text-gray-500"
                  } focus:outline-none`}
                />
              </div>

              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">Phone Number</label>
                <input
                  type="text"
                  name="mobile"
                  value={profileInfo.mobile}
                  onChange={handleChange}
                  readOnly={!isEditing}
                  className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition min-h-[52px] ${
                    isEditing
                      ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                      : "bg-gray-50 border-gray-200 text-gray-500"
                  } focus:outline-none`}
                />
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">WhatsApp Contact Number</label>
                <input
                  type="text"
                  name="whatsapp"
                  placeholder="e.g. +251912345678"
                  value={profileInfo.whatsapp}
                  onChange={handleChange}
                  readOnly={!isEditing}
                  className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition min-h-[52px] ${
                    isEditing
                      ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                      : "bg-gray-50 border-gray-200 text-gray-500"
                  } focus:outline-none`}
                />
                <span className="text-xs text-gray-400 mt-1 block">Displayed on your published product cards for WhatsApp buyers</span>
              </div>

              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">Telegram Username / Link</label>
                <input
                  type="text"
                  name="telegram"
                  placeholder="e.g. @green_admin or https://t.me/..."
                  value={profileInfo.telegram}
                  onChange={handleChange}
                  readOnly={!isEditing}
                  className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition min-h-[52px] ${
                    isEditing
                      ? "bg-white border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
                      : "bg-gray-50 border-gray-200 text-gray-500"
                  } focus:outline-none`}
                />
                <span className="text-xs text-gray-400 mt-1 block">Allows customer buyers to contact you directly on Telegram</span>
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 pt-2">
              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">User ID</label>
                <input
                  type="text"
                  value={userState._id || userId || ""}
                  readOnly
                  disabled
                  className="w-full px-4.5 py-3.5 rounded-xl border border-gray-200 bg-gray-50 text-gray-400 text-sm sm:text-base cursor-not-allowed min-h-[52px]"
                />
              </div>

              <div>
                <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">Role System Tier</label>
                <input
                  type="text"
                  value={userState.role || ""}
                  readOnly
                  disabled
                  className="w-full px-4.5 py-3.5 rounded-xl border border-gray-200 bg-gray-50 text-gray-400 text-sm sm:text-base cursor-not-allowed uppercase font-semibold min-h-[52px]"
                />
              </div>
            </div>

            {isEditing && (
              <div className="pt-4 flex justify-end">
                <button
                  type="button"
                  onClick={handleEditToggle}
                  className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition"
                >
                  Save Profile Changes
                </button>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

export default Profile;
