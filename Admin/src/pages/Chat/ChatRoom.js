import React, { useState, useEffect, useRef } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { useSelector } from "react-redux";
import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import io from "socket.io-client";
import { motion, AnimatePresence } from "framer-motion";
import {
  FaArrowLeft,
  FaPaperPlane,
  FaImage,
  FaSmile,
  FaEllipsisV,
  FaBox,
  FaCheck,
  FaCheckDouble,
} from "react-icons/fa";
import { BiDotsHorizontalRounded } from "react-icons/bi";

const ChatRoom = () => {
  const { roomId } = useParams();
  const navigate = useNavigate();
  const [messages, setMessages] = useState([]);
  const [products, setProducts] = useState([]);
  const [selectedProduct, setSelectedProduct] = useState(null);
  const [messageText, setMessageText] = useState("");
  const [loading, setLoading] = useState(true);
  const [roomDetails, setRoomDetails] = useState(null);
  const [typing, setTyping] = useState(false);
  const [socket, setSocket] = useState(null);
  const messagesEndRef = useRef(null);
  const userState = useSelector((state) => state.auth.user);

  useEffect(() => {
    fetchRoomDetails();
    fetchMessages();

    // Setup Socket.IO
    const newSocket = io(base_url.replace("/api/", ""), {
      withCredentials: true,
    });

    newSocket.emit("setup", userState);
    newSocket.emit("join_room", roomId);

    newSocket.on("new_message", (message) => {
      setMessages((prev) => [...prev, message]);
      scrollToBottom();
    });

    newSocket.on("user_typing", () => setTyping(true));
    newSocket.on("user_stop_typing", () => setTyping(false));

    setSocket(newSocket);

    return () => {
      newSocket.emit("leave_room", roomId);
      newSocket.disconnect();
    };
  }, [roomId]);

  const fetchRoomDetails = async () => {
    try {
      const token = JSON.parse(localStorage.getItem("user"))?.token;
      console.log('📥 Fetching room details for:', roomId);
      const response = await axios.get(`${base_url}chat/rooms/${roomId}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      console.log('📥 Room details response:', response.data);
      setRoomDetails(response.data.room);
      setProducts(response.data.room.products || []);
    } catch (error) {
      console.error('❌ Error fetching room details:', error);
      console.error('❌ Error response:', error.response?.data);
    }
  };

  const fetchMessages = async (productId = null) => {
    try {
      const token = JSON.parse(localStorage.getItem("user"))?.token;
      const url = productId
        ? `${base_url}chat/messages/${roomId}?productId=${productId}`
        : `${base_url}chat/messages/${roomId}`;

      console.log('📥 Fetching messages from:', url);
      const response = await axios.get(url, {
        headers: { Authorization: `Bearer ${token}` },
      });
      console.log('📥 Messages response:', response.data);
      setMessages(response.data.messages || []);
      markAsRead(productId);
    } catch (error) {
      console.error('❌ Error fetching messages:', error);
      console.error('❌ Error response:', error.response?.data);
    } finally {
      setLoading(false);
      scrollToBottom();
    }
  };

  const sendMessage = async () => {
    if (!messageText.trim()) return;

    try {
      const token = JSON.parse(localStorage.getItem("user"))?.token;
      const productId = selectedProduct?._id || selectedProduct?.id || selectedProduct?.productId;
      await axios.post(
        `${base_url}chat/messages`,
        {
          roomId,
          messageText: messageText.trim(),
          productId: productId,
        },
        {
          headers: { Authorization: `Bearer ${token}` },
        }
      );
      setMessageText("");
      const currentUserId = userState?._id || userState?.id;
      socket.emit("stop_typing", { roomId, userId: currentUserId });
    } catch (error) {
      console.error("Error sending message:", error);
    }
  };

  const markAsRead = async (productId = null) => {
    try {
      const token = JSON.parse(localStorage.getItem("user"))?.token;
      await axios.post(
        `${base_url}chat/messages/read`,
        { roomId, productId },
        {
          headers: { Authorization: `Bearer ${token}` },
        }
      );
    } catch (error) {
      console.error("Error marking as read:", error);
    }
  };

  const handleTyping = () => {
    if (socket) {
      const currentUserId = userState?._id || userState?.id;
      socket.emit("typing", {
        roomId,
        userId: currentUserId,
        userName: `${userState.firstname} ${userState.lastname}`,
      });

      setTimeout(() => {
        socket.emit("stop_typing", { roomId, userId: currentUserId });
      }, 1000);
    }
  };

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  };

  const formatTime = (date) => {
    return new Date(date).toLocaleTimeString("en-US", {
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  const selectProduct = (product) => {
    setSelectedProduct(product);
    const productId = product._id || product.id || product.productId;
    console.log('📦 Selected product ID:', productId, 'Product:', product);
    fetchMessages(productId);
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-gradient-to-br from-[#F7F8F5] to-[#E8F5EF]">
        <div className="text-center">
          <div className="animate-spin rounded-full h-16 w-16 border-b-4 border-emerald-500 mx-auto mb-4"></div>
          <p className="text-gray-600 font-medium">Loading conversation...</p>
        </div>
      </div>
    );
  }

  const currentUser = userState || JSON.parse(localStorage.getItem("user") || "null");
  const basePath = currentUser?.role === "merchant" ? "/merchant" : currentUser?.role === "superAdmin" ? "/superAdmin" : "/admin";

  return (
    <div className="flex flex-col h-screen bg-gray-50">
      {/* Header */}
      <div className="bg-white shadow-md border-b border-gray-200">
        <div className="max-w-6xl mx-auto px-4 py-3">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-3">
              <button
                onClick={() => navigate(`${basePath}/chat`)}
                className="p-2 hover:bg-gray-100 rounded-full transition-colors"
              >
                <FaArrowLeft className="text-gray-600" />
              </button>

              <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#1B4332]400 to-[#2D6A4F] flex items-center justify-center text-white font-bold text-lg shadow-lg">
                {roomDetails?.otherUserFirstname?.[0]?.toUpperCase() || "?"}
              </div>

              <div>
                <h2 className="text-lg font-bold text-gray-900">
                  {roomDetails?.otherUserFirstname} {roomDetails?.otherUserLastname}
                </h2>
                {typing ? (
                  <span className="text-sm text-[#1B4332] font-medium">typing...</span>
                ) : (
                  <span className="text-sm text-gray-500">
                    {selectedProduct ? selectedProduct.productTitle : "Online"}
                  </span>
                )}
              </div>
            </div>

            <button className="p-2 hover:bg-gray-100 rounded-full transition-colors">
              <FaEllipsisV className="text-gray-600" />
            </button>
          </div>
        </div>
      </div>

      {/* Product Tabs */}
      {products.length > 0 && (
        <div className="bg-white border-b border-gray-200 px-4 py-2 overflow-x-auto">
          <div className="flex space-x-2">
            <button
              onClick={() => {
                setSelectedProduct(null);
                fetchMessages();
              }}
              className={`px-4 py-2 rounded-full font-medium text-sm transition-all whitespace-nowrap ${
                !selectedProduct
                  ? "bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] text-white shadow-lg"
                  : "bg-gray-100 text-gray-700 hover:bg-gray-200"
              }`}
            >
              All Messages
            </button>
            {products.map((product) => {
              const productId = product._id || product.id || product.productId;
              const selectedProductId = selectedProduct?._id || selectedProduct?.id || selectedProduct?.productId;
              return (
                <button
                  key={productId}
                  onClick={() => selectProduct(product)}
                  className={`px-4 py-2 rounded-full font-medium text-sm transition-all whitespace-nowrap flex items-center space-x-2 ${
                    selectedProductId === productId
                      ? "bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] text-white shadow-lg"
                      : "bg-gray-100 text-gray-700 hover:bg-gray-200"
                  }`}
                >
                  <FaBox className="text-xs" />
                  <span>{product.productTitle || product.product_title || 'Product'}</span>
                  {product.unreadCount > 0 && (
                    <span className="bg-white text-[#1B4332] text-xs font-bold rounded-full w-5 h-5 flex items-center justify-center">
                      {product.unreadCount}
                    </span>
                  )}
                </button>
              );
            })}
          </div>
        </div>
      )}

      {/* Messages */}
      <div className="flex-1 overflow-y-auto p-4 space-y-4 bg-gradient-to-br from-gray-50 to-emerald-50">
        <AnimatePresence>
          {messages.map((message, index) => {
            const currentUserId = userState?._id || userState?.id;
            const messageSenderId = message.senderId || message.sender_id;
            const isOwnMessage = messageSenderId === currentUserId;
            return (
              <motion.div
                key={message._id || message.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0 }}
                transition={{ delay: index * 0.02 }}
                className={`flex ${isOwnMessage ? "justify-end" : "justify-start"}`}
              >
                <div
                  className={`max-w-xs lg:max-w-md xl:max-w-lg px-4 py-3 rounded-2xl shadow-md ${
                    isOwnMessage
                      ? "bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] text-white"
                      : "bg-white text-gray-900"
                  }`}
                >
                  <p className="text-sm break-words">{message.messageText || message.message_text}</p>
                  <div className={`flex items-center justify-end space-x-1 mt-1 ${isOwnMessage ? "text-white" : "text-gray-500"}`}>
                    <span className="text-xs">{formatTime(message.createdAt || message.created_at)}</span>
                    {isOwnMessage && (
                      <FaCheckDouble className="text-xs" />
                    )}
                  </div>
                </div>
              </motion.div>
            );
          })}
        </AnimatePresence>
        <div ref={messagesEndRef} />
      </div>

      {/* Input */}
      <div className="bg-white border-t border-gray-200 p-4">
        <div className="max-w-6xl mx-auto flex items-center space-x-3">
          <button className="p-3 hover:bg-gray-100 rounded-full transition-colors">
            <FaImage className="text-gray-600 text-xl" />
          </button>

          <input
            type="text"
            value={messageText}
            onChange={(e) => {
              setMessageText(e.target.value);
              handleTyping();
            }}
            onKeyPress={(e) => e.key === "Enter" && sendMessage()}
            placeholder="Type a message..."
            className="flex-1 px-4 py-3 border border-gray-300 rounded-full focus:outline-none focus:ring-2 focus:ring-[#2D6A4F] focus:border-transparent"
          />

          <button className="p-3 hover:bg-gray-100 rounded-full transition-colors">
            <FaSmile className="text-gray-600 text-xl" />
          </button>

          <button
            onClick={sendMessage}
            disabled={!messageText.trim()}
            className="bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] text-white p-4 rounded-full shadow-lg hover:shadow-xl transition-all disabled:opacity-50 disabled:cursor-not-allowed"
          >
            <FaPaperPlane />
          </button>
        </div>
      </div>
    </div>
  );
};

export default ChatRoom;
