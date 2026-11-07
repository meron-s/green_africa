import React, { useEffect, useState } from "react";
import { useDispatch, useSelector } from "react-redux";
import { getEachActivities } from "../../features/Activity/ActivitySlice";
import { Tag } from "antd";
import { useParams } from "react-router-dom";
import ImageModal from "../../components/ImageModel";
import {Link} from "react-router-dom"
import Loading from "../../utils/Loading" 
import { FaUserCircle } from "react-icons/fa";
import { IoMdPricetag } from "react-icons/io";

const ActivityDetail = () => {
  const { id } = useParams();
  const dispatch = useDispatch();
  const [loading, setLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [selectedImage, setSelectedImage] = useState("");

  const openModal = (imageUrl) => {
    setSelectedImage(imageUrl);
    setIsModalOpen(true);
  };

  const closeModal = () => {
    setIsModalOpen(false);
    setSelectedImage("");
  };

  useEffect(() => {
    dispatch(getEachActivities(id));
    setLoading(false);
  }, [dispatch, id]);

  const activityLog = useSelector((state) => state.activity.Eachactivities);

  if (loading) {
    return <div>
      <Loading />
    </div>;
  }

  if (!activityLog || activityLog.length === 0) {
    return <div className="text-center text-gray-500">No activities found</div>;
  }

  // General function to render nested object details dynamically
  const renderNestedObject = (data, excludeKeys = []) => {
    if (!data || typeof data !== "object") return <span>{String(data)}</span>;

    return (
      <div className="ml-6 border-l-2 border-gray-200 pl-4">
        {Object.entries(data).map(([key, value]) => {
          if (excludeKeys.includes(key)) return null;

          return (
            <div key={key} className="mb-2">
              {key === "secure_url" && typeof value === "string" ? (
                <div className="flex flex-col items-start">
                  <strong className="block mb-1">{key}:</strong>
                  <img
                    src={value}
                    alt="Product"
                    className="w-40 h-40 object-cover rounded-lg shadow-md"
                  />
                </div>
              ) : typeof value === "object" && value !== null ? (
                <div>
                  <strong>{key}:</strong>
                  {renderNestedObject(value, excludeKeys)}
                </div>
              ) : (
                <div>
                  <strong>{key}:</strong> {value !== undefined ? String(value) : "N/A"}
                </div>
              )}
            </div>
          );
        })}
      </div>
    );
  };

  // Render generic activity details based on action
  const renderDetails = (activity) => {
    switch (activity.resource) {
      case "Brand":
  if (activity.action === "create Brand") {
    return activity.details?.brandData ? (
      <div className="relative overflow-hidden bg-white shadow-md rounded-lg p-6 border border-gray-200 transition-all hover:shadow-xl hover:scale-[1.02]">
      {/* Top Section */}
      <div className="flex items-center space-x-3 mb-4">
        <div className="w-12 h-12 flex items-center justify-center bg-emerald-500 text-white text-2xl font-bold rounded-full">
          🆕
        </div>
        <h1 className="text-3xl font-bold text-gray-900">Brand Created</h1>
      </div>

      {/* Brand Info */}
      <div className="flex items-center space-x-3 text-lg font-medium text-gray-700">
        <IoMdPricetag className="text-[#1B4332] text-2xl" />
        <span>
          Brand Name:{" "}
          <span className="text-[#1B4332] font-semibold">
            {activity.details?.brandData?.title || "N/A"}
          </span>
        </span>
      </div>

      {/* Divider */}
      <div className="my-4 h-px bg-gray-300"></div>

      {/* User Info */}
      <div className="flex items-center space-x-3">
        <FaUserCircle className="text-gray-500 text-3xl" />
        <div className="flex flex-col">
          <span className="text-sm text-gray-500">Created by</span>
          <Link
            to={`/superAdmin/profile/${activity.user._id}`}
            className="text-[#1B4332] font-medium hover:underline"
          >
            {activity.user.firstname}
          </Link>
        </div>
      </div>
    </div>
    ) : null;
  } else if (activity.action === "Update Brand") {
    return activity.details?.updateBrand ? (
      <div className="p-6 bg-gradient-to-r from-green-50 to-green-100 rounded-xl shadow-lg">
        <h1 className="text-4xl font-extrabold text-green-700 mb-6 flex items-center">
          <span className="mr-3">🔄</span> Brand Updated
        </h1>
        <h2 className="text-2xl font-semibold text-gray-800">
          Brand Name:{" "}
          <span className="text-green-600">{activity.details?.updateBrand?.title}</span>
        </h2>
        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
      </div>
    ) : null;
  } else if (activity.action === "Delete Brand") {
    return activity.details?.deleteBrand ? (
      <div className="p-6 bg-gradient-to-r from-red-50 to-red-100 rounded-xl shadow-lg">
        <h1 className="text-4xl font-extrabold text-red-700 mb-6 flex items-center">
          <span className="mr-3">❌</span> Brand Deleted
        </h1>
        <h2 className="text-2xl font-semibold text-gray-800">
          Brand Name:{" "}
          <span className="text-red-600">{activity.details?.deleteBrand?.title}</span>
        </h2>
        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
      </div>
    ) : null;
  }



  case "Tag":
    if (activity.action === "Create Tag") {
        return activity.details?.newTag ? (
            <div className="p-6 bg-gradient-to-r from-green-100 to-green-50 rounded-lg shadow-lg">
                <h1 className="text-2xl font-semibold text-green-800 mb-2">Tag Created</h1>
                <p className="text-lg">
                    <span className="font-bold">Tag Name:</span>{" "}
                    <span className="text-green-600">{activity.details?.newTag?.title || "N/A"}</span>
                </p>
                <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
            </div>
        ) : null;
    } else if (activity.action === "Update Tag") {
        return activity.details?.updatedTag ? (
            <div className="p-6 bg-gradient-to-r from-purple-100 to-purple-50 rounded-lg shadow-lg">
                <h1 className="text-2xl font-semibold text-purple-800 mb-2">Tag Updated</h1>
                <p className="text-lg">
                    <span className="font-bold">Tag Name:</span>{" "}
                    <span className="text-purple-600">{activity.details?.updatedTag?.title || "N/A"}</span>
                </p>
                <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
            </div>
        ) : null;
    } else if (activity.action === "Delete Tag") {
        return activity.details?.deletedTag ? (
            <div className="p-6 bg-gradient-to-r from-pink-100 to-pink-50 rounded-lg shadow-lg">
                <h1 className="text-2xl font-semibold text-pink-800 mb-2">Tag Deleted</h1>
                <p className="text-lg">
                    <span className="font-bold">Tag Name:</span>{" "}
                    <span className="text-pink-600">{activity.details?.deletedTag?.title || "N/A"}</span>
                </p>
                <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
            </div>
        ) : null;
    }

    case "BlogCategory":
      if (activity.action === "create Blog Category") {
          return activity.details?.newCategory ? (
              <div className="p-6 bg-gradient-to-r from-indigo-100 to-indigo-50 rounded-lg shadow-lg">
                  <h1 className="text-2xl font-semibold text-indigo-800 mb-2">Blog Category Created</h1>
                  <p className="text-lg">
                      <span className="font-bold">Category Name:</span>{" "}
                      <span className="text-indigo-600">{activity.details?.newCategory?.title || "N/A"}</span>
                  </p>
                  <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
              </div>
          ) : null;
      }
      // Add similar structure for Update and Delete actions here
  
      else if (activity.action === "update Blog Category") {
        return activity.details?.updatedCategory ? (
            <div className="p-6 bg-gradient-to-r from-teal-100 to-teal-50 rounded-lg shadow-lg">
                <h1 className="text-2xl font-semibold text-teal-800 mb-2">Blog Category Updated</h1>
                <p className="text-lg">
                    <span className="font-bold">Category Name:</span>{" "}
                    <span className="text-teal-600">{activity.details?.updatedCategory?.title || "N/A"}</span>
                </p>
                <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
            </div>
        ) : null;
    } else if (activity.action === "delete Blog Category") {
        return activity.details?.deletedCategory ? (
            <div className="p-6 bg-gradient-to-r from-gray-100 to-gray-50 rounded-lg shadow-lg">
                <h1 className="text-2xl font-semibold text-gray-800 mb-2">Blog Category Deleted</h1>
                <p className="text-lg">
                    <span className="font-bold">Category Name:</span>{" "}
                    <span className="text-gray-600">{activity.details?.deletedCategory?.title || "N/A"}</span>
                </p>
                <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
            </div>
        ) : null;
    }


            case "Blog":
              if (activity.action==="create Blog"){
                return activity.details?.newBlog? (
                  <>
                    <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                      <h1 className="text-3xl font-semibold text-gray-800 mb-4">Blog  Details</h1>
                      <h2 className="text-xl font-bold text-gray-700">Blog Name: <span className="text-[#1B4332]">{activity.details?.newBlog?.title || "N/A"}</span></h2>
                      <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                    </div>
                  </>
                ) : null;
      
              }
              else if (activity.action==="Update Blog"){
                return activity.details?.updateBlog? (
                  <>
                    <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                      <h1 className="text-2xl font-bold text-[#1B4332]">Blog Name: {activity.details?.updateBlog?.title}</h1>
                      <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                     </div>
                  </>
                ) : null;
      
              }  
              else if (activity.action==="Delete Blog"){
                return activity.details?.deletedBlog? (
                  <>
                    <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                      <h1 className="text-2xl font-bold text-[#1B4332]">Blog  Name: {activity.details?.deletedBlog?.title}</h1>
                      <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                     </div>
                  </>
                ) : null;
      
              }

              case "Blog Subcategory":
                if (activity.action==="create Subcategory"){
                  return activity.details?.newCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">Sub category Blog Details</h1>
                        <h2 className="text-xl font-bold text-gray-700">Sub Category Blog Name: <span className="text-[#1B4332]">{activity.details?.newCategory?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="update Blog Subcategory"){
                  return activity.details?.updatedCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-2xl font-bold text-[#1B4332]">Blog Sub Category Name: {activity.details?.updatedCategory?.title}</h1>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }  
                else if (activity.action==="delete Blog Subcategory"){
                  return activity.details?.deletedCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-2xl font-bold text-[#1B4332]">Blog Sub Category Name: {activity.details?.deletedCategory?.title}</h1>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }
                case "Color":
                if (activity.action==="create Color"){
                  return activity.details?.newColor? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Color Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> color Name: <span className="text-[#1B4332]">{activity.details?.newColor?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="Update Color"){
                  return activity.details?.updatedColor? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-2xl font-bold text-[#1B4332]">Update Color Name: {activity.details?.updatedColor?.title}</h1>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }  
                else if (activity.action==="Delete Color"){
                  return activity.details?.deletedColor? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-2xl font-bold text-[#1B4332]">deleted Color Name: {activity.details?.deletedColor?.title}</h1>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }
                case "Coupon":
                if (activity.action==="create Coupon"){
                  return activity.details?.newCoupon? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Coupon Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> new Coupon Name: <span className="text-[#1B4332]">{activity.details?.newCoupon?.name || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> new Coupon Expiry: <span className="text-[#1B4332]">{activity.details?.newCoupon?.expiry || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> new Coupon discount: <span className="text-[#1B4332]">{activity.details?.newCoupon?.discount || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="update Coupon"){
                  return activity.details?.updatecoupon? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h2 className="text-xl font-bold text-gray-700"> update Coupon Name: <span className="text-[#1B4332]">{activity.details?.updatecoupon?.name || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> update Coupon Expiry: <span className="text-[#1B4332]">{activity.details?.updatecoupon?.expiry || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> update Coupon discount: <span className="text-[#1B4332]">{activity.details?.updatecoupon?.discount || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }  
                else if (activity.action==="Delete Coupon"){
                  return activity.details?.deletecoupon? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h2 className="text-xl font-bold text-gray-700">Delete Coupon Name: <span className="text-[#1B4332]">{activity.details?.deletecoupon?.name || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700">Delete Coupon Expiry: <span className="text-[#1B4332]">{activity.details?.deletecoupon?.expiry || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700">Delete Coupon discount: <span className="text-[#1B4332]">{activity.details?.deletecoupon?.discount || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }
                case "Document":
                if (activity.action==="create Document"){
                  return activity.details?.newDocument? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Document Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> new Document TinNumber: <span className="text-[#1B4332]">{activity.details?.newDocument?.TinNumber || "N/A"}</span></h2>
                        <h2>Document</h2>
                        <div className="flex flex-wrap gap-4">
                          {activity.details?.newDocument?.images.map((image, index) => (
                            <div key={index} className="w-40 h-40">
                              <img src={image.secure_url}
                              alt={`Image ${index + 1}`}
                              className="w-full h-full object-cover rounded-lg shadow-md"/>
                            </div>
                          ))}
                        </div>
                        <h2>Identification card</h2>
                        <div className="flex flex-wrap gap-4">
                          {activity.details?.newDocument?.idCardImages.map((image, index) => (
                            <div key={index} className="w-40 h-40">
                              <img src={image.secure_url}
                              alt={`Image ${index + 1}`}
                              className="w-full h-full object-cover rounded-lg shadow-md"/>
                            </div>
                          ))}
                        </div>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="Update Document"){
                  return activity.details?. updatedDocument? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">Update Document Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> Update Document TinNumber: <span className="text-[#1B4332]">{activity.details?. updatedDocument?.TinNumber || "N/A"}</span></h2>
                        <h2>Update Document</h2>
                        <div className="flex flex-wrap gap-4">
                          {activity.details?.updatedDocument?.images.map((image, index) => (
                            <div key={index} className="w-40 h-40">
                              <img src={image.secure_url}
                              alt={`Image ${index + 1}`}
                              className="w-full h-full object-cover rounded-lg shadow-md"/>
                            </div>
                          ))}
                        </div>
                        <h2>Identification card</h2>
                        <div className="flex flex-wrap gap-4">
                          {activity.details?.updatedDocument?.idCardImages.map((image, index) => (
                            <div key={index} className="w-40 h-40">
                              <img src={image.secure_url}
                              alt={`Image ${index + 1}`}
                              className="w-full h-full object-cover rounded-lg shadow-md"/>
                            </div>
                          ))}
                        </div>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }  
                else if (activity.action==="Delete Document"){
                  return activity.details?.result? (
                    <>
                       <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">Delete Document Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> Update Document TinNumber: <span className="text-[#1B4332]">{activity.details?.result?.TinNumber || "N/A"}</span></h2>
                        <h2>Document</h2>
                        <div className="flex flex-wrap gap-4">
                          {activity.details?.result?.images.map((image, index) => (
                            <div key={index} className="w-40 h-40">
                              <img src={image.secure_url}
                              alt={`Image ${index + 1}`}
                              className="w-full h-full object-cover rounded-lg shadow-md"/>
                            </div>
                          ))}
                        </div>
                        <h2>Identification card</h2>
                        <div className="flex flex-wrap gap-4">
                          {activity.details?.updatedDocument?.idCardImages.map((image, index) => (
                            <div key={index} className="w-40 h-40">
                              <img src={image.secure_url}
                              alt={`Image ${index + 1}`}
                              className="w-full h-full object-cover rounded-lg shadow-md"/>
                            </div>
                          ))}
                        </div>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                case "Enquiry":
                if (activity.action==="create Enquiry"){
                  return activity.details?.newEnquiry? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Enquiry Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> new Enquiry Name: <span className="text-[#1B4332]">{activity.details?.newEnquiry?.name || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> new Enquiry Email: <span className="text-[#1B4332]">{activity.details?.newEnquiry?.email|| "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> new Enquiry Moblil Number: <span className="text-[#1B4332]">{activity.details?.newEnquiry?.mobile || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> new Enquiry comment: <span className="text-[#1B4332]">{activity.details?.newEnquiry?.comment || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> new Enquiry status: <span className="text-[#1B4332]">{activity.details?.newEnquiry?.status || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="Update Enquiry"){
                  return activity.details?. updatedEnquiry? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                      <h1 className="text-3xl font-semibold text-gray-800 mb-4">update Enquiry Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> update Enquiry Name: <span className="text-[#1B4332]">{activity.details?.updatedEnquiry?.name || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> update Enquiry Email: <span className="text-[#1B4332]">{activity.details?.updatedEnquiry?.email|| "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700">update Enquiry Moblil Number: <span className="text-[#1B4332]">{activity.details?.updatedEnquiry?.mobile || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> updateEnquiry comment: <span className="text-[#1B4332]">{activity.details?.updatedEnquiry?.comment || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700">update Enquiry status: <span className="text-[#1B4332]">{activity.details?.updatedEnquiry?.status || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updateed by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }  
                else if (activity.action==="Delete  Enquiry"){
                  return activity.details?.deletedEnquiry? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                      <h1 className="text-3xl font-semibold text-gray-800 mb-4">Delete Enquiry Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> Deleted Enquiry Name: <span className="text-[#1B4332]">{activity.details?.deletedEnquiry?.name || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> Deleted Enquiry Email: <span className="text-[#1B4332]">{activity.details?.deletedEnquiry?.email|| "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> Deleted Enquiry Moblil Number: <span className="text-[#1B4332]">{activity.details?.deletedEnquiry?.mobile || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700"> Deleted Enquiry comment: <span className="text-[#1B4332]">{activity.details?.deletedEnquiry?.comment || "N/A"}</span></h2>
                        <h2 className="text-xl font-bold text-gray-700">Deleted Enquiry status: <span className="text-[#1B4332]">{activity.details?.deletedEnquiry?.status || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }
                case "Category":
                if (activity.action==="Create Category"){
                  return activity.details?.newCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Category Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> new Category Name: <span className="text-[#1B4332]">{activity.details?.newCategory?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="Update Category"){
                  return activity.details?.updatedCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h2 className="text-xl font-bold text-gray-700"> update Category Name: <span className="text-[#1B4332]">{activity.details?.updatedCategory?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                } 
                else if (activity.action==="Delete Category"){
                  return activity.details?.deletedCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h2 className="text-xl font-bold text-gray-700">Delete Category Name: <span className="text-[#1B4332]">{activity.details?.deletecoupon?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                } 
                case "Product":
  if (activity.action === "create Product") {
    return activity.details?.newProduct ? (
      <>
        <div className="p-8 bg-gradient-to-br from-gray-100 to-gray-50 rounded-xl shadow-lg">
          <h1 className="text-3xl font-extrabold text-gray-800 mb-6 text-center">
            🛍️ Product Overview
          </h1>

          {/* Product Info Section */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="bg-white p-6 rounded-lg shadow-md">
              <h2 className="text-xl font-semibold text-gray-700 mb-4">Product Details</h2>
              <div className="space-y-3">
                {[
                  { label: "Name", value: activity.details?.newProduct?.title },
                  { label: "Slug", value: activity.details?.newProduct?.slug },
                  { label: "Price", value: `$${activity.details?.newProduct?.price || "N/A"}` },
                  { label: "Old Price", value: `$${activity.details?.newProduct?.oldPrice || "N/A"}` },
                  { label: "Category", value: activity.details?.newProduct?.category },
                  { label: "Subcategory", value: activity.details?.newProduct?.subcategory },
                  { label: "Brand", value: activity.details?.newProduct?.brand },
                  { label: "Quantity", value: activity.details?.newProduct?.quantity },
                ].map((item, index) => (
                  <div key={index} className="flex justify-between">
                    <span className="font-medium text-gray-600">{item.label}:</span>
                    <span className="text-gray-800">{item.value || "N/A"}</span>
                  </div>
                ))}
              </div>
            </div>

            <div className="bg-white p-6 rounded-lg shadow-md">
              <h2 className="text-xl font-semibold text-gray-700 mb-4">Description</h2>
              <p className="text-gray-600">
                {activity.details?.newProduct?.description
                  ? new DOMParser().parseFromString(
                      activity.details.newProduct.description,
                      "text/html"
                    ).body.textContent
                  : "No description provided."}
              </p>
            </div>
          </div>

          {/* Colors Section */}
          <div className="mt-8">
            <h3 className="text-2xl font-semibold text-gray-800 mb-4 text-center">🎨 Product Image</h3>
            {activity.details?.newProduct?.colors?.length > 0 ? (
              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                {activity.details?.newProduct?.colors.map((color, index) => (
                  <div key={index} className="bg-white rounded-lg shadow-md p-4">
  
                    <div className="grid grid-cols-2 gap-4">
                      {color.images.map((image, imgIndex) => (
                        <img
                          key={imgIndex}
                          src={image.secure_url}
                          alt={`Color ${index + 1} Image`}
                          className="w-full h-64 object-cover rounded-md cursor-pointer hover:scale-105 transform transition"
                          onClick={() => openModal(image.secure_url)}
                        />
                      ))}
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-gray-600 text-center">No colors available for this product.</p>
            )}
          </div>
          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
        </div>

        {/* Image Modal */}
        <ImageModal isOpen={isModalOpen} imageUrl={selectedImage} onClose={closeModal} />
      </>
    ) : null;
  }

  else if (activity.action === "Update Product") {
    return activity.details?.updateProduct ? (
      <>
        <div className="p-8 bg-gradient-to-br from-gray-100 to-gray-50 rounded-xl shadow-lg">
          <h1 className="text-3xl font-extrabold text-gray-800 mb-6 text-center">
            🔄 Update Product Details
          </h1>
  
          {/* Updated Product Information */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="bg-white p-6 rounded-lg shadow-md">
              <h2 className="text-xl font-semibold text-gray-700 mb-4">Product Information</h2>
              <div className="space-y-3">
                {[
                  { label: "Name", value: activity.details?.updateProduct?.title },
                  { label: "Slug", value: activity.details?.updateProduct?.slug },
                  { label: "Description", value: activity.details?.updateProduct?.description ? new DOMParser().parseFromString(activity.details.updateProduct.description, "text/html").body.textContent : "N/A" },
                  { label: "Price", value: `$${activity.details?.updateProduct?.price || "N/A"}` },
                  { label: "Old Price", value: `$${activity.details?.updateProduct?.oldPrice || "N/A"}` },
                  { label: "Category", value: activity.details?.updateProduct?.category },
                  { label: "Subcategory", value: activity.details?.updateProduct?.subcategory },
                  { label: "Brand", value: activity.details?.updateProduct?.brand },
                  { label: "Quantity", value: activity.details?.updateProduct?.quantity },
                  { label: "Sold", value: activity.details?.updateProduct?.sold || 0 },
                ].map((item, index) => (
                  <div key={index} className="flex justify-between">
                    <span className="font-medium text-gray-600">{item.label}:</span>
                    <span className="text-gray-800">{item.value || "N/A"}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
  
          {/* Colors Section */}
          <div className="mt-8">
            <h3 className="text-2xl font-semibold text-gray-800 mb-4 text-center">🎨 Updated Colors</h3>
            {activity.details?.updateProduct?.colors && activity.details?.updateProduct?.colors.length > 0 ? (
              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                {activity.details.updateProduct.colors.map((color, index) => (
                  <div key={index} className="bg-white rounded-lg shadow-md p-4">
                    <h4 className="text-lg font-medium text-gray-700 mb-2">
                      Color: <span className="text-[#1B4332]">{color.color}</span>
                    </h4>
                    <div className="grid grid-cols-2 gap-4">
                      {color.images.map((image, imgIndex) => (
                        <img
                          key={imgIndex}
                          src={image.secure_url}
                          alt={`Color ${index + 1} Image`}
                          className="w-full h-32 object-cover rounded-md cursor-pointer hover:scale-105 transform transition"
                          onClick={() => openModal(image.secure_url)}
                        />
                      ))}
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-gray-600 text-center">No colors available for this product.</p>
            )}
          </div>
          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
        </div>
  
        {/* Image Modal */}
        <ImageModal isOpen={isModalOpen} imageUrl={selectedImage} onClose={closeModal} />
      </>
    ) : null;
  }
  
  else if (activity.action === "Delete Product") {
    return activity.details?.deletedProduct ? (
      <>
        <div className="p-6 bg-white rounded-lg shadow-lg hover:shadow-xl transition-shadow duration-300 ease-in-out">
          <h1 className="text-3xl font-semibold text-gray-800 mb-4">Deleted Product Details</h1>
  
          <div className="border-t border-gray-200 mt-4 pt-4 space-y-3">
            <h2 className="text-xl font-bold text-gray-700">Deleted Product:{" "}
              <span className="text-[#1B4332]">{activity.details?.deletedProduct?.title || "N/A"}</span>
            </h2>
  
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <strong className="block text-gray-700">Slug:</strong>
                <span className="text-gray-600">{activity.details?.deletedProduct?.slug || "N/A"}</span>
              </div>
              <div>
                <strong className="block text-gray-700">Price:</strong>
                <span className="text-gray-600">${activity.details?.deletedProduct?.price || "N/A"}</span>
              </div>
              <div>
                <strong className="block text-gray-700">Old Price:</strong>
                <span className="text-gray-600">${activity.details?.deletedProduct?.oldPrice || "N/A"}</span>
              </div>
              <div>
                <strong className="block text-gray-700">Category:</strong>
                <span className="text-gray-600">{activity.details?.deletedProduct?.category || "N/A"}</span>
              </div>
              <div>
                <strong className="block text-gray-700">Subcategory:</strong>
                <span className="text-gray-600">{activity.details?.deletedProduct?.subcategory || "N/A"}</span>
              </div>
              <div>
                <strong className="block text-gray-700">Brand:</strong>
                <span className="text-gray-600">{activity.details?.deletedProduct?.brand || "N/A"}</span>
              </div>
            </div>
  
            <div className="mt-4 space-y-2">
              <div>
                <strong className="block text-gray-700">Description:</strong>
                <p className="text-gray-600">{activity.details?.deletedProduct?.description
                  ? new DOMParser().parseFromString(activity.details.deletedProduct.description, "text/html").body.textContent
                  : "N/A"}</p>
              </div>
  
              <div>
                <strong className="block text-gray-700">Quantity:</strong>
                <span className="text-gray-600">{activity.details?.deletedProduct?.quantity || "N/A"}</span>
              </div>
              <div>
                <strong className="block text-gray-700">Sold:</strong>
                <span className="text-gray-600">{activity.details?.deletedProduct?.sold || 0}</span>
              </div>
            </div>
          </div>
  
          <div className="mt-6">
            <h3 className="text-lg font-semibold text-gray-800 mb-4">Available Colors:</h3>
            {activity.details?.deletedProduct?.colors && activity.details?.deletedProduct?.colors.length > 0 ? (
              activity.details?.deletedProduct?.colors.map((color, index) => (
                <div key={index} className="mb-6">
                  <p className="text-gray-700 font-semibold text-lg">Color: {color.color}</p>
                  <div className="flex flex-wrap gap-4 mt-2">
                    {color.images.map((image, imgIndex) => (
                      <div key={imgIndex} className="relative">
                        <img
                          src={image.secure_url}
                          alt={`Color ${index + 1} Image`}
                          className="w-32 h-32 object-cover rounded-lg shadow-lg hover:scale-105 transition-transform duration-300 ease-in-out"
                          onClick={() => openModal(image.secure_url)}
                        />
                      </div>
                    ))}
                  </div>
                </div>
              ))
            ) : (
              <p className="text-gray-600">No colors available for this product.</p>
            )}
          </div>
          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
        </div>
  
        {/* Modal for image preview */}
        <ImageModal isOpen={isModalOpen} imageUrl={selectedImage} onClose={closeModal} />
      </>
    ) : null;
  }
  
                case "SubCategory":
                if (activity.action==="create SubCategory"){
                  return activity.details?.newCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new SubCategory Details</h1>
                        <h2 className="text-xl font-bold text-gray-700"> new SubCategory Name: <span className="text-[#1B4332]">{activity.details?.newCategory?.name || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="Update SubCategory"){
                  return activity.details?.updatedCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h2 className="text-xl font-bold text-gray-700"> update SubCategory  Name: <span className="text-[#1B4332]">{activity.details?.updatedCategory?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }  
                else if (activity.action==="Delete SubCategory"){
                  return activity.details?.deletedCategory? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h2 className="text-xl font-bold text-gray-700">Delete SubCategory Name: <span className="text-[#1B4332]">{activity.details?.deletedCategory?.title || "N/A"}</span></h2>
                        <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                }
                case "Promotion":
                if (activity.action==="create Promotion"){
                  return activity.details?.newPromotion? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                        <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Promotion Details</h1>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
  <h1 className="text-3xl font-semibold text-gray-800 mb-4">Promotion Details</h1>
  
  <div className="space-y-4">
    <h2 className="text-xl font-bold text-gray-700">
      Promotion Code: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.newPromotion?.code || "N/A"}
      </span>
    </h2>
    
    <h2 className="text-xl font-bold text-gray-700">
      Discount Type: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.newPromotion?.discountType || "N/A"}
      </span>
    </h2>
    
    <h2 className="text-xl font-bold text-gray-700">
      Amount: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.newPromotion?.amount || "N/A"}
      </span>
    </h2>
    
    <h2 className="text-xl font-bold text-gray-700">
      Expiration Date: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.newPromotion?.expirationDate || "N/A"}
      </span>
    </h2>
  </div>
</div>

<div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                      </div>
                    </>
                  ) : null;
        
                }
                else if (activity.action==="Update Promotion"){
                  return activity.details?.updatedPromotion? (
                    <>
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                      <div className="p-6 bg-gray-100 rounded-lg shadow-md">
  <h1 className="text-3xl font-semibold text-gray-800 mb-4">Promotion Details</h1>
  
  <div className="space-y-4">
    <h2 className="text-xl font-bold text-gray-700">
      Promotion Code: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.updatedPromotion?.code || "N/A"}
      </span>
    </h2>
    
    <h2 className="text-xl font-bold text-gray-700">
      Discount Type: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.updatedPromotion?.discountType || "N/A"}
      </span>
    </h2>
    
    <h2 className="text-xl font-bold text-gray-700">
      Amount: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.updatedPromotion?.amount || "N/A"}
      </span>
    </h2>
    
    <h2 className="text-xl font-bold text-gray-700">
      Expiration Date: 
      <span className="text-[#1B4332] ml-2">
        {activity.details?.updatedPromotion?.expirationDate || "N/A"}
      </span>
    </h2>
  </div>
</div>

<div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                       </div>
                    </>
                  ) : null;
        
                } 
                case "Size":
                  if (activity.action==="create Size"){
                    return activity.details?.newSize? (
                      <>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                          <h1 className="text-3xl font-semibold text-gray-800 mb-4">new Size Details</h1>
                          <h2 className="text-xl font-bold text-gray-700"> new Size Name: <span className="text-[#1B4332]">{activity.details?.newSize?.title || "N/A"}</span></h2>
                          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                        </div>
                      </>
                    ) : null;
          
                  }
                  else if (activity.action==="Update Size"){
                    return activity.details?.updatedSize? (
                      <>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                          <h2 className="text-xl font-bold text-gray-700"> update Size  Name: <span className="text-[#1B4332]">{activity.details?.updatedSize?.title || "N/A"}</span></h2>
                          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                         </div>
                      </>
                    ) : null;
          
                  }  
                  else if (activity.action==="Delete Size"){
                    return activity.details?.deleteSize? (
                      <>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                          <h2 className="text-xl font-bold text-gray-700">Delete Size Name: <span className="text-[#1B4332]">{activity.details?.deleteSize?.title || "N/A"}</span></h2>
                          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                         </div>
                      </>
                    ) : null;
          
                  }
                  case "Store":
                  if (activity.action==="Create store"){
                    return activity.details?.newStore? (
                      <>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                          <h1 className="text-3xl font-semibold text-gray-800 mb-4">New store Details</h1>
                          <h2 className="text-xl font-bold text-gray-700"> new Store Name: <span className="text-[#1B4332]">{activity.details?.newStore?.storeName || "N/A"}</span></h2>
                          <h2 className="text-xl font-bold text-gray-700"> new Store Address: <span className="text-[#1B4332]">{activity.details?.newStore?.address || "N/A"}</span></h2>
                          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Created by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                        </div>
                      </>
                    ) : null;
          
                  }
                  else if (activity.action==="Update store"){
                    return activity.details?.updatedStore? (
                      <>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                          <h1 className="text-3xl font-semibold text-gray-800 mb-4">Update store Details</h1>
                          <h2 className="text-xl font-bold text-gray-700"> Update Store Name: <span className="text-[#1B4332]">{activity.details?.updatedStore?.storeName || "N/A"}</span></h2>
                          <h2 className="text-xl font-bold text-gray-700"> Update Store Address: <span className="text-[#1B4332]">{activity.details?.updatedStore?.address || "N/A"}</span></h2>
                          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Updated by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                        </div>
                      </>
                    ) : null;
          
                  }  
                  else if (activity.action==="Delete store"){
                    return activity.details?.deletedStore? (
                      <>
                        <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                          <h1 className="text-3xl font-semibold text-gray-800 mb-4">Delete store Details</h1>
                          <h2 className="text-xl font-bold text-gray-700">Delete store Name: <span className="text-[#1B4332]">{activity.details?.deletedStore?.storeName || "N/A"}</span></h2>
                          <h2 className="text-xl font-bold text-gray-700">Delete store Address: <span className="text-[#1B4332]">{activity.details?.deletedStore?.address || "N/A"}</span></h2>
                          <div className="flex items-center mt-4">
          <span className="font-bold text-gray-700 w-40">Deleted by:</span>
          <Link
          to={`/superAdmin/profile/${activity.user._id}`} 
          className="text-[#1B4332] hover:underline"> {activity.user.firstname}
          </Link>
        </div>
                        </div>
                      </>
                    ) : null;
          
                  }
                  case "Package":
                    if (activity.action === "Create Package") {
                      return activity.details?.newPackage ? (
                        <>
                          <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                            <h1 className="text-3xl font-semibold text-gray-800 mb-4">
                              New Package Details
                            </h1>
                            <h2 className="text-xl font-bold text-gray-700">
                              Package Name:{" "}
                              <span className="text-[#1B4332]">
                                {activity.details?.newPackage?.name || "N/A"}
                              </span>
                            </h2>
                            <h2 className="text-xl font-bold text-gray-700">
                              Package Duration:{" "}
                              <span className="text-[#1B4332]">
                                {activity.details?.newPackage?.duration || "N/A"} days
                              </span>
                            </h2>
                            <h2 className="text-xl font-bold text-gray-700">
                              Package Amount:{" "}
                              <span className="text-[#1B4332]">
                                ${activity.details?.newPackage?.amount || "N/A"}
                              </span>
                            </h2>
                            <div className="flex items-center mt-4">
                              <span className="font-bold text-gray-700 w-40">Created by:</span>
                              <Link
                                to={`/superAdmin/profile/${activity.user._id}`}
                                className="text-[#1B4332] hover:underline"
                              >
                                {activity.user.firstname}
                              </Link>
                            </div>
                          </div>
                        </>
                      ) : null;
                    } else if (activity.action === "Update Package") {
                      return activity.details?.updatedPackage ? (
                        <>
                          <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                            <h1 className="text-3xl font-semibold text-gray-800 mb-4">
                              Updated Package Details
                            </h1>
                            <h2 className="text-xl font-bold text-gray-700">
                              Updated Name:{" "}
                              <span className="text-[#1B4332]">
                                {activity.details?.updatedPackage?.name || "N/A"}
                              </span>
                            </h2>
                            <h2 className="text-xl font-bold text-gray-700">
                              Updated Duration:{" "}
                              <span className="text-[#1B4332]">
                                {activity.details?.updatedPackage?.duration || "N/A"} days
                              </span>
                            </h2>
                            <h2 className="text-xl font-bold text-gray-700">
                              Updated Amount:{" "}
                              <span className="text-[#1B4332]">
                                ${activity.details?.updatedPackage?.amount || "N/A"}
                              </span>
                            </h2>
                            <div className="flex items-center mt-4">
                              <span className="font-bold text-gray-700 w-40">Updated by:</span>
                              <Link
                                to={`/superAdmin/profile/${activity.user._id}`}
                                className="text-[#1B4332] hover:underline"
                              >
                                {activity.user.firstname}
                              </Link>
                            </div>
                          </div>
                        </>
                      ) : null;
                    } else if (activity.action === "Delete Package") {
                      return activity.details?.deletedPackage ? (
                        <>
                          <div className="p-6 bg-gray-100 rounded-lg shadow-md">
                            <h1 className="text-3xl font-semibold text-gray-800 mb-4">
                              Deleted Package Details
                            </h1>
                            <h2 className="text-xl font-bold text-gray-700">
                              Deleted Name:{" "}
                              <span className="text-[#1B4332]">
                                {activity.details?.deletedPackage?.name || "N/A"}
                              </span>
                            </h2>
                            <h2 className="text-xl font-bold text-gray-700">
                              Deleted Duration:{" "}
                              <span className="text-[#1B4332]">
                                {activity.details?.deletedPackage?.duration || "N/A"} days
                              </span>
                            </h2>
                            <h2 className="text-xl font-bold text-gray-700">
                              Deleted Amount:{" "}
                              <span className="text-[#1B4332]">
                                ${activity.details?.deletedPackage?.amount || "N/A"}
                              </span>
                            </h2>
                            <div className="flex items-center mt-4">
                              <span className="font-bold text-gray-700 w-40">Deleted by:</span>
                              <Link
                                to={`/superAdmin/profile/${activity.user._id}`}
                                className="text-[#1B4332] hover:underline"
                              >
                                {activity.user.firstname}
                              </Link>
                            </div>
                          </div>
                        </>
                      ) : null;
                    }
      default:
        return (
          <div>
            <h3 className="text-lg font-bold text-gray-700 mt-4">Details</h3>
            <p>No additional details available for this action.</p>
          </div>
        );
    }
  };

  return (
    <div className="p-6 bg-white rounded-lg shadow-md">
      <h2 className="mb-6 text-2xl font-semibold text-gray-800">Activity Log</h2>

      <div className="flex flex-col space-y-6">
        {activityLog.map((activity, index) => (
          <div key={index} className="border rounded-lg p-4 bg-gray-50 shadow-sm">
            {/* Display ID and Timestamp */}
            <div className="flex items-center mb-4">
              <span className="font-bold text-gray-700 w-32">Date:</span>
              <span className="text-gray-600">
                {new Date(activity.timestamp).toLocaleString()}
              </span>
            </div>
            <div className="flex items-center mb-4">
              <span className="font-bold text-gray-700 w-32">Action:</span>
              <span className="text-gray-600">{activity.action}</span>
            </div>
            

            {/* Display detailed information dynamically */}
            <div>{renderDetails(activity)}</div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default ActivityDetail;
