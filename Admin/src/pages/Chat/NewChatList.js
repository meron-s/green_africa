import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { useSelector } from "react-redux";
import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { getAuthToken, getChatSocket, getCurrentUserId, handleChatAuthFailure } from "../../utils/chatSocket";
import { FaComments, FaUser } from "react-icons/fa";
import { BiMessageDetail } from "react-icons/bi";
import { motion, AnimatePresence } from "framer-motion";
import { getDashboardBasePath, isStaffRole, isSuperAdminRole } from "../../utils/dashboardPath";

const NewChatList = () => {
  const navigate = useNavigate();
  const [contacts, setContacts] = useState([]);
  const [loading, setLoading] = useState(true);
  const userState = useSelector((state) => state.auth.user);

  const user = userState || JSON.parse(localStorage.getItem("user") || "null");
  const isStaff = isStaffRole(user);
  const isSuperAdmin = isSuperAdminRole(user);

  useEffect(() => {
    fetchChatList();

    const socket = getChatSocket();
    const currentUserId = getCurrentUserId();
    const handleThreadUpdate = (payload = {}) => {
      // Platform-wide monitoring is strictly for SuperAdmin
      if (isSuperAdmin) {
        fetchChatList(false);
        return;
      }

      // Regular Admin only updates if this thread belongs to products they published (merchantId)
      const thread = payload.thread || payload.merchantThread || payload.customerThread;
      const threadMerchantId = payload.merchantId || thread?.merchantId || thread?.merchant_id;
      const threadCustomerId = payload.customerId || thread?.customerId || thread?.customer_id;

      const belongsToCurrentUser =
        String(threadMerchantId || "") === String(currentUserId) ||
        String(threadCustomerId || "") === String(currentUserId);

      if (belongsToCurrentUser) fetchChatList(false);
    };
    const handleRefresh = () => fetchChatList();
    const handleVisibilityChange = () => {
      if (!document.hidden) fetchChatList();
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
  }, [isSuperAdmin]);

  const fetchChatList = async (showLoading = true) => {
    try {
      const token = getAuthToken();
      if (!token) {
        setContacts([]);
        setLoading(false);
        return;
      }

      if (showLoading) setLoading(true);
      const endpoint = isSuperAdmin ? `${base_url}chat/admin/chats` : `${base_url}chat/my-chats?as=merchant`;
      const response = await axios.get(endpoint, {
        headers: { Authorization: `Bearer ${token}` },
      });
      
      setContacts(response.data.chats || []);
    } catch (error) {
      if (error.response?.status === 401) {
        handleChatAuthFailure();
        return;
      }
      console.error("❌ Error fetching chat list:", error);
    } finally {
      if (showLoading) setLoading(false);
    }
  };

  const formatTime = (date) => {
    if (!date) return "";
    const messageDate = new Date(date);
    const now = new Date();
    const diffTime = Math.abs(now - messageDate);
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays === 0) {
      return messageDate.toLocaleTimeString("en-US", {
        hour: "2-digit",
        minute: "2-digit",
      });
    } else if (diffDays === 1) {
      return "Yesterday";
    } else if (diffDays < 7) {
      return messageDate.toLocaleDateString("en-US", { weekday: "short" });
    } else {
      return messageDate.toLocaleDateString("en-US", {
        month: "short",
        day: "numeric",
      });
    }
  };

  const basePath = getDashboardBasePath(user);

  const openCustomerProducts = (contact) => {
    const customerId = contact.otherUserId || contact.other_user_id;
    const merchantId = contact.merchantId || contact.merchant_id;
    if (isSuperAdmin && merchantId) {
      navigate(`${basePath}/chat/customer/${customerId}?merchantId=${merchantId}`);
      return;
    }
    navigate(`${basePath}/chat/customer/${customerId}`);
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-gradient-to-br from-[#F7F8F5] to-[#E8F5EF]">
        <div className="text-center">
          <div className="animate-spin rounded-full h-16 w-16 border-4 border-emerald-100 border-t-[#1B4332] mx-auto mb-4"></div>
          <p className="text-gray-600 font-medium">Loading chats...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 via-emerald-50 to-gray-50">
      {/* Header */}
      <div className="bg-white shadow-md sticky top-0 z-10">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between py-4">
            <div className="flex items-center space-x-3">
              <div className="bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] p-3 rounded-xl shadow-lg">
                <FaComments className="text-white text-2xl" />
              </div>
              <div>
                <h1 className="text-2xl font-bold text-gray-900">
                  Customer Messages
                </h1>
                <p className="text-sm text-gray-500">
                  {contacts.length} {isStaff ? "conversation" : "customer"}{contacts.length !== 1 ? "s" : ""}
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Contact List */}
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
        {contacts.length === 0 ? (
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            className="text-center py-20"
          >
            <div className="bg-gradient-to-br from-[#1B4332]100 to-emerald-50 rounded-full p-8 w-32 h-32 mx-auto mb-6 flex items-center justify-center shadow-lg">
              <BiMessageDetail className="text-6xl text-[#1B4332]" />
            </div>
            <h3 className="text-2xl font-bold text-gray-900 mb-2">
              No Conversations Yet
            </h3>
            <p className="text-gray-600 max-w-md mx-auto">
              Customer messages will appear here when they inquire about products.
            </p>
          </motion.div>
        ) : (
          <div className="grid gap-3">
            <AnimatePresence>
              {contacts.map((contact, index) => {
                const otherUserId = contact.otherUserId || contact.other_user_id;
                const merchantId = contact.merchantId || contact.merchant_id;
                const firstName = contact.otherUserFirstname || contact.other_user_firstname || '';
                const lastName = contact.otherUserLastname || contact.other_user_lastname || '';
                const displayName = `${firstName} ${lastName}`.trim() || 'Customer';
                const merchantFirst = contact.merchantFirstname || contact.merchant_firstname || '';
                const merchantLast = contact.merchantLastname || contact.merchant_lastname || '';
                const merchantName = `${merchantFirst} ${merchantLast}`.trim() || 'Merchant';
                const threadCount = contact.threadCount || contact.thread_count || 0;
                const unreadCount = contact.unreadCount || contact.unread_count || 0;
                const lastMessageAt = contact.lastMessageAt || contact.last_message_at;
                const lastMessageText = contact.lastMessageText || contact.last_message_text;

                return (
                  <motion.div
                    key={`${merchantId || "m"}-${otherUserId}`}
                    initial={{ opacity: 0, x: -20 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: 20 }}
                    transition={{ delay: index * 0.05 }}
                    onClick={() => openCustomerProducts(contact)}
                    className="bg-white rounded-2xl shadow-md hover:shadow-xl transition-all duration-300 cursor-pointer overflow-hidden group"
                  >
                    <div className="p-4 sm:p-5">
                      <div className="flex items-start space-x-4">
                        {/* Avatar */}
                        <div className="relative flex-shrink-0">
                          <div className="w-14 h-14 rounded-full bg-gradient-to-br from-blue-400 to-[#2D6A4F] flex items-center justify-center text-white font-bold text-xl shadow-lg group-hover:scale-110 transition-transform">
                            {displayName[0]?.toUpperCase() || "C"}
                          </div>
                        </div>

                        {/* Content */}
                        <div className="flex-1 min-w-0">
                          <div className="flex items-start justify-between mb-1">
                            <div className="flex items-center space-x-2">
                              <h3 className="text-lg font-bold text-gray-900 truncate">
                                {displayName}
                              </h3>
                              <FaUser className="text-[#2D6A4F] text-xs" />
                            </div>
                            <span className="text-xs text-gray-500 font-medium ml-2">
                              {formatTime(lastMessageAt)}
                            </span>
                          </div>

                          <p className="text-sm text-gray-600 truncate mb-2">
                            {lastMessageText || `${threadCount} product${threadCount !== 1 ? 's' : ''} discussed`}
                          </p>

                          {/* Products Count */}
                          <div className="flex items-center space-x-2">
                            <span className="text-xs bg-emerald-100 text-[#1B4332] px-2 py-1 rounded-full font-medium">
                              {threadCount} product{threadCount !== 1 ? "s" : ""}
                            </span>
                            {isSuperAdmin && (
                              <span className="text-xs bg-emerald-100 text-emerald-800 px-2 py-1 rounded-full font-medium">
                                {merchantName}
                              </span>
                            )}
                          </div>
                        </div>

                        {/* Unread Badge */}
                        {unreadCount > 0 && (
                          <motion.div
                            initial={{ scale: 0 }}
                            animate={{ scale: 1 }}
                            className="flex-shrink-0 bg-gradient-to-r from-[#1B4332] to-red-500 text-white text-xs font-bold rounded-full w-6 h-6 flex items-center justify-center shadow-lg"
                          >
                            {unreadCount > 9 ? "9+" : unreadCount}
                          </motion.div>
                        )}
                      </div>
                    </div>

                    {/* Hover Effect Border */}
                    <div className="h-1 bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] transform scale-x-0 group-hover:scale-x-100 transition-transform origin-left"></div>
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

export default NewChatList;
