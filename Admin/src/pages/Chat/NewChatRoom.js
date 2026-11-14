import React, { useState, useEffect, useRef } from "react";
import { useParams, useNavigate, useLocation } from "react-router-dom";
import { useSelector } from "react-redux";
import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { getAuthToken, getChatSocket, handleChatAuthFailure } from "../../utils/chatSocket";
import { isStaffRole, isSuperAdminRole } from "../../utils/dashboardPath";
import { motion, AnimatePresence } from "framer-motion";
import {
  FaArrowLeft,
  FaCheck,
  FaPaperPlane,
  FaCheckDouble,
  FaEye,
} from "react-icons/fa";

const NewChatRoom = () => {
  const { threadId } = useParams();
  const navigate = useNavigate();
  const location = useLocation();
  const [messages, setMessages] = useState([]);
  const [messageText, setMessageText] = useState("");
  const [loading, setLoading] = useState(true);
  const [threadInfo, setThreadInfo] = useState({
    customerName: location.state?.customerName || "Customer",
    merchantName: location.state?.merchantName || "Merchant",
    customerId: location.state?.customerId || "",
    merchantId: location.state?.merchantId || "",
    productTitle: location.state?.productTitle || "",
  });
  const messagesEndRef = useRef(null);
  const messagesContainerRef = useRef(null);
  const userState = useSelector((state) => state.auth.user);
  const user = userState || JSON.parse(localStorage.getItem("user") || "null");
  const currentUserId = user?._id || user?.id;
  const isSuperAdmin = isSuperAdminRole(user);
  const isParticipant =
    String(threadInfo?.merchantId || threadInfo?.merchant_id || "") === String(currentUserId) ||
    String(threadInfo?.customerId || threadInfo?.customer_id || "") === String(currentUserId);
  const isMonitor = isSuperAdmin && !isParticipant;

  useEffect(() => {
    fetchThread();
    fetchMessages();
    const socket = getChatSocket();

    socket?.emit("join_thread", { threadId });

    const handleNewMessage = (message) => {
      const messageThreadId = message.threadId || message.thread_id || message.roomId || message.room_id;
      if (String(messageThreadId) !== String(threadId)) return;

      const senderId = message.senderId || message.sender_id;
      mergeMessages([message], true);

      if (!isMonitor && String(senderId) !== String(currentUserId)) {
        socket.emit("mark_thread_read", { threadId });
        window.dispatchEvent(new Event("chat:changed"));
      }
    };

    const handleMessagesRead = (payload = {}) => {
      if (String(payload.threadId || payload.roomId || "") !== String(threadId)) return;
      const readerId = String(payload.userId || "");
      setMessages((prev) =>
        prev.map((message) => {
          const senderId = message.senderId || message.sender_id;
          if (String(senderId) === readerId) return message;
          return { ...message, isRead: true, is_read: true };
        })
      );
    };

    socket?.on("new_message", handleNewMessage);
    socket?.on("messages_read", handleMessagesRead);

    return () => {
      socket?.emit("leave_thread", { threadId });
      socket?.off("new_message", handleNewMessage);
      socket?.off("messages_read", handleMessagesRead);
    };
  }, [threadId, currentUserId, isMonitor]);

  const fetchThread = async () => {
    try {
      const token = getAuthToken();
      if (!token) return;
      const response = await axios.get(`${base_url}chat/thread/${threadId}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      const thread = response.data.thread;
      if (thread) {
        const fname = thread.customerFirstname || thread.customer_firstname || "";
        const lname = thread.customerLastname || thread.customer_lastname || "";
        const mfname = thread.merchantFirstname || thread.merchant_firstname || "";
        const mlname = thread.merchantLastname || thread.merchant_lastname || "";
        setThreadInfo({
          customerName: `${fname} ${lname}`.trim() || "Customer",
          merchantName: `${mfname} ${mlname}`.trim() || "Merchant",
          customerId: String(thread.customerId || thread.customer_id || ""),
          merchantId: String(thread.merchantId || thread.merchant_id || ""),
          productTitle: thread.productTitle || thread.product_title || "",
          productPrice: thread.productPrice || thread.product_price,
        });
      }
    } catch (error) {
      if (error.response?.status === 401) {
        handleChatAuthFailure();
        return;
      }
      console.error("Error fetching thread:", error);
    }
  };

  const fetchMessages = async (showLoading = true) => {
    try {
      if (showLoading) setLoading(true);
      
      const token = getAuthToken();
      if (!token) return;
      
      const response = await axios.get(`${base_url}chat/thread/${threadId}/messages`, {
        headers: { Authorization: `Bearer ${token}` },
      });

      if (response.data.thread) {
        const thread = response.data.thread;
        const fname = thread.customerFirstname || thread.customer_firstname || "";
        const lname = thread.customerLastname || thread.customer_lastname || "";
        const mfname = thread.merchantFirstname || thread.merchant_firstname || "";
        const mlname = thread.merchantLastname || thread.merchant_lastname || "";
        setThreadInfo((prev) => ({
          customerName: `${fname} ${lname}`.trim() || prev.customerName || "Customer",
          merchantName: `${mfname} ${mlname}`.trim() || prev.merchantName || "Merchant",
          customerId: String(thread.customerId || thread.customer_id || prev.customerId || ""),
          merchantId: String(thread.merchantId || thread.merchant_id || prev.merchantId || ""),
          productTitle: thread.productTitle || thread.product_title || prev.productTitle || "",
          productPrice: thread.productPrice || thread.product_price || prev.productPrice,
        }));
      }
      
      mergeMessages(response.data.messages || [], true);
      window.dispatchEvent(new Event("chat:changed"));
    } catch (error) {
      if (error.response?.status === 401) {
        handleChatAuthFailure();
        return;
      }
      console.error("❌ Error fetching messages:", error);
    } finally {
      if (showLoading) setLoading(false);
    }
  };

  const sendMessage = async () => {
    if (isMonitor) return; // Non-participant superAdmin cannot send messages in monitoring mode
    if (!messageText.trim()) return;

    const text = messageText.trim();
    setMessageText("");

    try {
      const token = getAuthToken();
      const socket = getChatSocket();
      let sentBySocket = false;
      
      if (socket) {
        socket.emit(
          "send_thread_message",
          { threadId, messageText: text },
          (response = {}) => {
            if (response.success && response.message) {
              sentBySocket = true;
              mergeMessages([response.message], true);
              window.dispatchEvent(new Event("chat:changed"));
            }
          }
        );
      }

      window.setTimeout(async () => {
        if (sentBySocket || !token) return;
        try {
          const response = await axios.post(
            `${base_url}chat/thread/${threadId}/message`,
            { messageText: text },
            {
              headers: { Authorization: `Bearer ${token}` },
            }
          );

          if (response.data.message) {
            mergeMessages([response.data.message], true);
            window.dispatchEvent(new Event("chat:changed"));
          }
        } catch (error) {
          if (error.response?.status === 401) {
            handleChatAuthFailure();
            return;
          }
          console.error("❌ Error sending message:", error);
        }
      }, socket ? 1500 : 0);
    } catch (error) {
      if (error.response?.status === 401) {
        handleChatAuthFailure();
        return;
      }
      console.error("❌ Error sending message:", error);
    }
  };

  const mergeMessages = (incomingMessages, scrollIfAtBottom = false) => {
    if (!incomingMessages.length) return;

    const shouldScroll = scrollIfAtBottom && isNearBottom();
    setMessages((prev) => {
      const byId = new Map();
      [...prev, ...incomingMessages].forEach((message) => {
        const id = message._id || message.id;
        if (id) byId.set(String(id), message);
      });

      return Array.from(byId.values()).sort((a, b) => {
        const aDate = new Date(a.createdAt || a.created_at || 0).getTime();
        const bDate = new Date(b.createdAt || b.created_at || 0).getTime();
        return aDate - bDate;
      });
    });

    if (shouldScroll) {
      requestAnimationFrame(scrollToBottom);
    }
  };

  const isNearBottom = () => {
    const node = messagesContainerRef.current;
    if (!node) return true;
    return node.scrollHeight - node.scrollTop - node.clientHeight < 120;
  };

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  };

  const formatTime = (date) => {
    if (!date) return "";
    return new Date(date).toLocaleTimeString("en-US", {
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="text-center">
          <div className="animate-spin rounded-full h-16 w-16 border-4 border-emerald-100 border-t-[#1B4332] mx-auto mb-4"></div>
          <p className="text-gray-600">Loading conversation...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="flex flex-col h-screen bg-gray-50">
      {/* Header */}
      <div className="bg-white shadow-md border-b">
        <div className="max-w-6xl mx-auto px-4 py-3">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-3">
              <button
                onClick={() => navigate(-1)}
                className="p-2 hover:bg-gray-100 rounded-full transition-colors"
                title="Back"
              >
                <FaArrowLeft className="text-gray-600" />
              </button>

              {isMonitor ? (
                /* SuperAdmin Platform Monitoring Header with both Customer and Admin info */
                <div className="flex items-center space-x-3">
                  <div className="flex items-center -space-x-2">
                    <div className="w-10 h-10 rounded-full bg-gradient-to-br from-emerald-500 to-teal-600 flex items-center justify-center text-white font-bold text-sm shadow border-2 border-white" title="Customer">
                      {threadInfo?.customerName?.[0]?.toUpperCase() || "C"}
                    </div>
                    <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#1B4332] to-[#2D6A4F] flex items-center justify-center text-white font-bold text-sm shadow border-2 border-white" title="Admin">
                      {threadInfo?.merchantName?.[0]?.toUpperCase() || "A"}
                    </div>
                  </div>

                  <div>
                    <div className="flex items-center space-x-2">
                      <span className="font-bold text-gray-900 text-sm sm:text-base">
                        {threadInfo?.customerName || "Customer"}
                      </span>
                      <span className="text-xs px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-700 font-semibold">
                        Customer
                      </span>
                      <span className="text-gray-400 text-xs">↔</span>
                      <span className="font-bold text-gray-900 text-sm sm:text-base">
                        {threadInfo?.merchantName || "Admin"}
                      </span>
                      <span className="text-xs px-2 py-0.5 rounded-full bg-emerald-100 text-[#1B4332] font-semibold">
                        Assigned Admin
                      </span>
                    </div>
                    <div className="text-xs text-gray-500 flex items-center space-x-2 mt-0.5">
                      <span>Product: <strong className="text-gray-700">{threadInfo?.productTitle || "Product inquiry"}</strong></span>
                      {threadInfo?.productPrice && (
                        <span>&bull; ETB {threadInfo.productPrice}</span>
                      )}
                    </div>
                  </div>
                </div>
              ) : (
                /* Admin or Customer Header */
                <div className="flex items-center space-x-3">
                  <div className="w-12 h-12 rounded-full bg-gradient-to-br from-blue-400 to-[#2D6A4F] flex items-center justify-center text-white font-bold text-lg shadow-lg">
                    {threadInfo?.customerName?.[0]?.toUpperCase() || "C"}
                  </div>

                  <div>
                    <h2 className="text-lg font-bold text-gray-900">
                      {threadInfo?.customerName || "Customer"}
                    </h2>
                    <span className="text-sm text-gray-500">
                      Product: <strong>{threadInfo?.productTitle || "Product inquiry"}</strong>
                    </span>
                  </div>
                </div>
              )}
            </div>

            {isMonitor && (
              <div className="hidden sm:flex items-center space-x-1 px-3 py-1.5 rounded-full bg-emerald-50 text-[#1B4332] border border-blue-200 text-xs font-medium">
                <FaEye className="text-[#1B4332]" />
                <span>Monitoring Mode</span>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Messages */}
      <div
        ref={messagesContainerRef}
        className="flex-1 overflow-y-auto p-4 space-y-4 bg-gradient-to-br from-gray-50 to-emerald-50"
      >
        <AnimatePresence>
          {messages.map((message, index) => {
            const senderId = String(message.senderId || message.sender_id || "");
            const senderRole = String(message.senderRole || message.sender_role || "").toLowerCase();
            const messageTextContent = message.messageText || message.message_text || "";
            const createdAt = message.createdAt || message.created_at;
            const isRead = message.isRead === true || message.is_read === true;

            // Positioning Logic:
            // For Admin / SuperAdmin:
            //   Customer messages -> RIGHT side (justify-end)
            //   Merchant messages -> LEFT side (justify-start)
            // For non-staff (Merchant/Customer):
            //   Own message -> RIGHT side, other message -> LEFT side
            let isCustomer = false;
            if (senderRole === "customer" || senderRole === "user") {
              isCustomer = true;
            } else if (senderRole === "merchant") {
              isCustomer = false;
            } else if (threadInfo?.customerId && senderId === String(threadInfo.customerId)) {
              isCustomer = true;
            } else if (threadInfo?.merchantId && senderId === String(threadInfo.merchantId)) {
              isCustomer = false;
            }

            const isRightSide = isMonitor
              ? isCustomer
              : senderId === String(currentUserId);

            // Display sender tag name
            const senderName = isMonitor
              ? (isCustomer
                  ? `Customer • ${message.senderFirstname || threadInfo?.customerName || "Customer"}`
                  : `Admin • ${message.senderFirstname || threadInfo?.merchantName || "Admin"}`)
              : null;

            return (
              <motion.div
                key={message._id || message.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0 }}
                transition={{ delay: index * 0.02 }}
                className={`flex ${isRightSide ? "justify-end" : "justify-start"}`}
              >
                <div
                  className={`max-w-xs lg:max-w-md xl:max-w-lg px-4 py-2.5 shadow-md ${
                    isRightSide
                      ? isMonitor
                        ? "bg-gradient-to-r from-emerald-600 to-teal-600 text-white rounded-2xl rounded-tr-sm"
                        : "bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] text-white rounded-2xl"
                      : "bg-white text-gray-900 border border-gray-200 rounded-2xl rounded-tl-sm"
                  }`}
                >
                  {/* Sender Tag for Monitoring view */}
                  {isMonitor && senderName && (
                    <div
                      className={`text-[11px] font-bold tracking-wide mb-1 ${
                        isRightSide ? "text-emerald-100" : "text-[#1B4332]"
                      }`}
                    >
                      {senderName}
                    </div>
                  )}

                  <p className="text-sm break-words leading-relaxed">{messageTextContent}</p>

                  <div
                    className={`flex items-center justify-end space-x-1 mt-1 ${
                      isRightSide ? "text-white/80" : "text-gray-500"
                    }`}
                  >
                    <span className="text-[11px]">{formatTime(createdAt)}</span>
                    {isRead ? (
                      <FaCheckDouble className={`text-[11px] ${isRightSide && isMonitor ? "text-teal-200" : ""}`} />
                    ) : (
                      <FaCheck className="text-[11px]" />
                    )}
                  </div>
                </div>
              </motion.div>
            );
          })}
        </AnimatePresence>
        <div ref={messagesEndRef} />
      </div>

      {/* Input Area */}
      {isMonitor ? (
        <div className="bg-white border-t py-3 px-4 shadow-inner">
          <div className="max-w-6xl mx-auto flex items-center justify-center space-x-3 text-xs text-gray-600 font-medium">
            <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 animate-pulse"></span>
            <span>Platform Moderation &amp; Monitoring Mode</span>
          </div>
        </div>
      ) : (
        <div className="bg-white border-t p-4">
          <div className="max-w-6xl mx-auto flex items-center space-x-3">
            <input
              type="text"
              value={messageText}
              onChange={(e) => setMessageText(e.target.value)}
              onKeyPress={(e) => e.key === "Enter" && sendMessage()}
              placeholder="Type a message..."
              className="flex-1 px-4 py-3 border border-gray-300 rounded-full focus:outline-none focus:ring-2 focus:ring-[#2D6A4F] focus:border-transparent"
            />

            <button
              onClick={sendMessage}
              disabled={!messageText.trim()}
              className="bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] text-white p-4 rounded-full shadow-lg hover:shadow-xl transition-all disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <FaPaperPlane />
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export default NewChatRoom;

