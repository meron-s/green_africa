import React, { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";
import { getaOrder } from "../../features/auth/authSlice";
import { Collapse } from "antd";
import { config } from "../../utils/axiosconfig";
import { getEachMechantProduct } from "../../features/product/productSlice";
import Loading from "../../utils/Loading";
import { FaUser, FaEnvelope, FaPhoneAlt, FaMapMarkerAlt, FaCity, FaGlobe, FaMailBulk, FaMoneyBillWave, FaCheckCircle, FaUserTag } from 'react-icons/fa';

const { Panel } = Collapse;

const OrderDetails = () => {
  const [previewImage, setPreviewImage] = useState(null);
  const { id } = useParams();
  const dispatch = useDispatch();

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user"));
    dispatch(getaOrder(id, config));
    dispatch(getEachMechantProduct(user._id)); // Fetch merchant's products
  }, [dispatch, id]);

  const { productsMerchant } = useSelector((state) => state.product);
  // console.log("🚀 ~ OrderDetails ~ productsMerchant:", productsMerchant.data)
  const order = useSelector((state) => state.auth.singleorder?.orders);
  //console.log("🚀 ~ OrderDetails ~ order:", order)

  if (!order) return <div className="text-center text-gray-500"><Loading /></div>;

  return (
    <div className="p-6 bg-white rounded-lg shadow-md">
      <h2 className="mb-6 text-2xl font-semibold text-gray-800">Order Details</h2>

      <div className="bg-white p-6 rounded-lg shadow-lg space-y-6">
        <div className="flex flex-col space-y-4">
          <div className="flex items-center">
            <FaUser className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">First Name:</span>
            <span className="text-gray-600">{order.first_name}</span>
          </div>
          <div className="flex items-center">
            <FaUser className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Last Name:</span>
            <span className="text-gray-600">{order.last_name}</span>
          </div>
          <div className="flex items-center">
            <FaEnvelope className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Email:</span>
            <span className="text-gray-600">{order.email}</span>
          </div>
          <div className="flex items-center">
            <FaPhoneAlt className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Phone Number:</span>
            <span className="text-gray-600">{order.phone_number}</span>
          </div>
          <div className="flex items-center">
            <FaMapMarkerAlt className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Address:</span>
            <span className="text-gray-600">{order.address}</span>
          </div>
          <div className="flex items-center">
            <FaCity className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">City:</span>
            <span className="text-gray-600">{order.city}</span>
          </div>
          <div className="flex items-center">
            <FaGlobe className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Country:</span>
            <span className="text-gray-600">{order.country}</span>
          </div>
          <div className="flex items-center">
            <FaMailBulk className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Postal Code:</span>
            <span className="text-gray-600">{order.postalCode}</span>
          </div>
          <div className="flex items-center">
            <FaMoneyBillWave className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Total Price:</span>
            <span className="text-gray-600">${order.totalPrice}</span>
          </div>
          <div className="flex items-center">
            <FaMoneyBillWave className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Total Price After Discount:</span>
            <span className="text-gray-600">${order.totalPriceAfterDiscount}</span>
          </div>
          <div className="flex items-center">
            <FaCheckCircle className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Order Status:</span>
            <span>{order.orderStatus}</span>
          </div>
          <div className="flex items-center">
            <FaUserTag className="text-gray-600 w-5 h-5 mr-2" />
            <span className="font-semibold text-gray-800 w-40">Assigned To:</span>
            <span className="text-gray-600">{order.assignedTo ? order.assignedTo : "Not Assigned"}</span>
          </div>
        </div>
      </div>


      {/* Order Items */}
      <div className="mt-8">
        <h3 className="text-xl font-semibold text-gray-800 mb-4">Order Items</h3>
        <Collapse accordion>
          {order.cart?.map((item, index) => {
            // Find the product details using product ID
            const product = productsMerchant?.data?.find((p) => p._id === item.product || p._id === item.product._id);
            

            return (
    <Panel header={`Product ${index + 1}`} key={index}>
      <div className="p-4 rounded bg-gray-100 flex flex-col items-center">
        {/* Product Images */}
        <div className="mb-4 flex justify-center gap-3 flex-wrap">
          {product.colors?.map((color, colorIndex) =>
            color.images?.slice(0, 2).map((image, imageIndex) => (
              <img
                key={`${colorIndex}-${imageIndex}`}
                src={image.secure_url || "Product Image"}
                alt={`${product.title}`}
                className="w-24 h-24 object-cover rounded shadow cursor-pointer transition-transform hover:scale-110"
                onClick={() => setPreviewImage(image.secure_url)}
              />
            ))
          )}
        </div>

        {/* Image Preview Modal */}
        {previewImage && (
          <div
            className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50"
            onClick={() => setPreviewImage(null)}
          >
            <img src={previewImage} alt="Preview" className="max-w-lg max-h-[80vh] rounded-lg shadow-lg" />
          </div>
        )}

        {/* Product Details */}
        <div className="text-center">
          <p className="font-semibold text-gray-800">{product?.title || "Unknown Product"}</p>
          <p className="text-gray-600">Category: {product?.category || "N/A"}</p>
          <p className="text-gray-600">Subcategory: {product?.subcategory || "N/A"}</p>
          <p className="text-gray-600">Quantity: {item.quantity}</p>
          <p className="text-gray-600">Size: {item.size}</p>
          <p className="text-gray-600">Price: {item.price} ETB</p>
        </div>
      </div>
    </Panel>
  );

          })}
        </Collapse>
      </div>
    </div>
  );
};

export default OrderDetails;
