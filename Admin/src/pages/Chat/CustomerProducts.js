import React, { useState, useEffect } from "react";
import { useParams, useNavigate, useSearchParams } from "react-router-dom";
import { useSelector } from "react-redux";
import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { getAuthToken, getChatSocket, getCurrentUserId, handleChatAuthFailure } from "../../utils/chatSocket";
import { FaArrowLeft, FaBox } from "react-icons/fa";
import { motion, AnimatePresence } from "framer-motion";
import { getDashboardBasePath, isStaffRole, isSuperAdminRole } from "../../utils/dashboardPath";

const CustomerProducts = () => {
  const { customerId } = useParams();
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const [threads, setThreads] = useState([]);
  const [loading, setLoading] = useState(true);
  const [customerName, setCustomerName] = useState("");
  const userState = useSelector((state) => state.auth.user);
  const user = userState || JSON.parse(localStorage.getItem("user") || "null");
  const isStaff = isStaffRole(user);
  const isSuperAdmin = isSuperAdminRole(user);
  const merchantId = searchParams.get("merchantId");
  const basePath = getDashboardBasePath(user);

  useEffect(() => {
    fetchProductThreads();

    const socket = getChatSocket();
    const currentUserId = getCurrentUserId();
    const handleThreadUpdate = (payload = {}) => {
      const thread = payload.thread || payload.merchantThread || payload.customerThread;
      const threadCustomerId =
        payload.customerId || thread?.customerId || thread?.customer_id;
      const threadMerchantId =
        payload.merchantId || thread?.merchantId || thread?.merchant_id;

      if (
        String(threadCustomerId || "") === String(customerId) &&
        (isSuperAdmin || !threadMerchantId || String(threadMerchantId) === currentUserId)
      ) {
        fetchProductThreads(false);
      }
    };
    const handleRefresh = () => fetchProductThreads();
    const handleVisibilityChange = () => {
      if (!document.hidden) fetchProductThreads();
    };

    socket?.on("thread_updated", handleThreadUpdate);
    window.addEventListener("focus", handleRefresh);
    window.addEventListener("chat:changed", handleRefresh);
    document.addEventListener("visibilitychange", handleVisibilityChange);

    return () => {
      socket?.off("thread_updated", handleThreadUpdate);
      window.removeEventListener("focus", handleRefresh);
      window.removeEventListener("chat:changed", handleRefresh);
      document.removeEventListener("visibilitychange", handleVisibilityChange);
    };
  }, [customerId, merchantId, isSuperAdmin]);

  const fetchProductThreads = async (showLoading = true) => {
    try {
      const token = getAuthToken();
      if (!token) {
        setThreads([]);
        setLoading(false);
        return;
      }

      if (showLoading) setLoading(true);
      const endpoint =
        isSuperAdmin
          ? `${base_url}chat/admin/products/${customerId}${merchantId ? `?merchantId=${merchantId}` : ""}`
          : `${base_url}chat/admin/products/${customerId}`;
      const response = await axios.get(endpoint, {
        headers: { Authorization: `Bearer ${token}` },
      });
      
      const threadsData = response.data.threads || [];
      setThreads(threadsData);
      
      // Get customer name from first thread
      if (threadsData.length > 0) {
        const first = threadsData[0];
        const fname = first.customerFirstname || first.customer_firstname || '';
        const lname = first.customerLastname || first.customer_lastname || '';
        setCustomerName(`${fname} ${lname}`.trim() || 'Customer');
      }
    } catch (error) {
      if (error.response?.status === 401) {
        handleChatAuthFailure();
        return;
      }
      console.error("❌ Error fetching threads:", error);
    } finally {
      if (showLoading) setLoading(false);
    }
  };

  const openThread = (thread) => {
    navigate(`${basePath}/chat/thread/${thread._id || thread.id}`, {
      state: {
        productTitle: thread.productTitle || thread.product_title,
        customerName: customerName,
      },
    });
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="animate-spin rounded-full h-16 w-16 border-4 border-emerald-100 border-t-[#1B4332]"></div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-[#F7F8F5] to-[#E8F5EF]">
      {/* Header */}
      <div className="bg-white shadow-md">
        <div className="max-w-6xl mx-auto px-4 py-4">
          <div className="flex items-center space-x-3">
            <button
              onClick={() => navigate(`${basePath}/chat`)}
              className="p-2 hover:bg-gray-100 rounded-full transition-colors"
            >
              <FaArrowLeft className="text-gray-600" />
            </button>
            <div>
              <h1 className="text-xl font-bold text-gray-900">{customerName}</h1>
              <p className="text-sm text-gray-500">
                {threads.length} product{threads.length !== 1 ? "s" : ""} discussed
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* Product List */}
      <div className="max-w-6xl mx-auto px-4 py-6">
        {threads.length === 0 ? (
          <div className="text-center py-20">
            <FaBox className="text-6xl text-gray-300 mx-auto mb-4" />
            <p className="text-gray-600">No products discussed</p>
          </div>
        ) : (
          <div className="grid gap-3">
            <AnimatePresence>
              {threads.map((thread, index) => {
                const threadId = thread._id || thread.id;
                const productTitle = thread.productTitle || thread.product_title || 'Product';
                const productPrice = thread.productPrice || thread.product_price;
                const productImages = thread.productImages || thread.product_images || [];
                const unreadCount = thread.unreadCount || thread.unread_count || 0;
                const lastMessageText = thread.lastMessageText || thread.last_message_text;
                
                const imageUrl = Array.isArray(productImages) && productImages.length > 0
                  ? productImages[0]
                  : null;

                return (
                  <motion.div
                    key={threadId}
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: index * 0.05 }}
                    onClick={() => openThread(thread)}
                    className="bg-white rounded-xl shadow-md hover:shadow-xl transition-all cursor-pointer p-4"
                  >
                    <div className="flex items-center space-x-4">
                      {/* Product Image */}
                      <div className="w-16 h-16 bg-gray-200 rounded-lg flex-shrink-0 overflow-hidden">
                        {imageUrl ? (
                          <img
                            src={imageUrl}
                            alt={productTitle}
                            className="w-full h-full object-cover"
                          />
                        ) : (
                          <div className="w-full h-full flex items-center justify-center">
                            <FaBox className="text-gray-400" />
                          </div>
                        )}
                      </div>

                      {/* Product Info */}
                      <div className="flex-1 min-w-0">
                        <h3 className="font-bold text-gray-900 truncate">{productTitle}</h3>
                        <p className="text-sm text-gray-600 truncate">
                          {lastMessageText || "Start conversation..."}
                        </p>
                        {productPrice && (
                          <p className="text-sm font-bold text-green-600 mt-1">
                            {Number(productPrice).toFixed(2)} ETB
                          </p>
                        )}
                      </div>

                      {/* Unread Badge */}
                      {unreadCount > 0 && (
                        <div className="bg-[#1B4332] text-white text-xs font-bold rounded-full w-6 h-6 flex items-center justify-center">
                          {unreadCount}
                        </div>
                      )}
                    </div>
                  </motion.div>
                );
              })}
            </AnimatePresence>
          </div>
        )}
      </div>
    </div>
  );
};

export default CustomerProducts;
