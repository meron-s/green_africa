import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { useSelector } from "react-redux";
import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { FaComments, FaStore, FaUser, FaCircle } from "react-icons/fa";
import { BiMessageDetail } from "react-icons/bi";
import { motion, AnimatePresence } from "framer-motion";

const ChatList = () => {
  const navigate = useNavigate();
  const [rooms, setRooms] = useState([]);
  const [loading, setLoading] = useState(true);
  const [totalUnread, setTotalUnread] = useState(0);
  const userState = useSelector((state) => state.auth.user);

  useEffect(() => {
    fetchChatRooms();
    fetchUnreadCount();
  }, []);

  const fetchChatRooms = async () => {
    try {
      const token = JSON.parse(localStorage.getItem("user"))?.token;
      const response = await axios.get(`${base_url}chat/rooms`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      setRooms(response.data.rooms || []);
    } catch (error) {
      console.error("Error fetching chat rooms:", error);
    } finally {
      setLoading(false);
    }
  };

  const fetchUnreadCount = async () => {
    try {
      const token = JSON.parse(localStorage.getItem("user"))?.token;
      const response = await axios.get(`${base_url}chat/unread`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      setTotalUnread(response.data.unreadCount || 0);
    } catch (error) {
      console.error("Error fetching unread count:", error);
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

  const user = userState || JSON.parse(localStorage.getItem("user") || "null");
  const basePath = user?.role === "merchant" ? "/merchant" : user?.role === "superAdmin" ? "/superAdmin" : "/admin";

  const openChat = (room) => {
    navigate(`${basePath}/chat/${room._id}`);
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-gradient-to-br from-[#F7F8F5] to-[#E8F5EF]">
        <div className="text-center">
          <div className="animate-spin rounded-full h-16 w-16 border-b-4 border-emerald-500 mx-auto mb-4"></div>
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
                <h1 className="text-2xl font-bold text-gray-900">Messages</h1>
                <p className="text-sm text-gray-500">
                  {rooms.length} conversation{rooms.length !== 1 ? "s" : ""}
                </p>
              </div>
            </div>
            {totalUnread > 0 && (
              <motion.div
                initial={{ scale: 0 }}
                animate={{ scale: 1 }}
                className="bg-gradient-to-r from-[#1B4332] to-red-500 text-white px-4 py-2 rounded-full font-bold shadow-lg"
              >
                {totalUnread} unread
              </motion.div>
            )}
          </div>
        </div>
      </div>

      {/* Chat List */}
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
        {rooms.length === 0 ? (
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            className="text-center py-20"
          >
            <div className="bg-gradient-to-br from-[#1B4332]100 to-emerald-50 rounded-full p-8 w-32 h-32 mx-auto mb-6 flex items-center justify-center shadow-lg">
              <BiMessageDetail className="text-6xl text-[#1B4332]" />
            </div>
            <h3 className="text-2xl font-bold text-gray-900 mb-2">
              No conversations yet
            </h3>
            <p className="text-gray-600 max-w-md mx-auto">
              Start chatting with {userState?.role === "merchant" ? "customers" : "merchants"} about products!
            </p>
          </motion.div>
        ) : (
          <div className="grid gap-3">
            <AnimatePresence>
              {rooms.map((room, index) => (
                <motion.div
                  key={room._id}
                  initial={{ opacity: 0, x: -20 }}
                  animate={{ opacity: 1, x: 0 }}
                  exit={{ opacity: 0, x: 20 }}
                  transition={{ delay: index * 0.05 }}
                  onClick={() => openChat(room)}
                  className="bg-white rounded-2xl shadow-md hover:shadow-xl transition-all duration-300 cursor-pointer overflow-hidden group"
                >
                  <div className="p-4 sm:p-5">
                    <div className="flex items-start space-x-4">
                      {/* Avatar */}
                      <div className="relative flex-shrink-0">
                        <div className="w-14 h-14 rounded-full bg-gradient-to-br from-[#1B4332]400 to-[#2D6A4F] flex items-center justify-center text-white font-bold text-xl shadow-lg group-hover:scale-110 transition-transform">
                          {room.otherUserFirstname?.[0]?.toUpperCase() || "?"}
                        </div>
                        {/* Online indicator (optional) */}
                        <div className="absolute bottom-0 right-0 w-4 h-4 bg-green-500 rounded-full border-2 border-white"></div>
                      </div>

                      {/* Content */}
                      <div className="flex-1 min-w-0">
                        <div className="flex items-start justify-between mb-1">
                          <div className="flex items-center space-x-2">
                            <h3 className="text-lg font-bold text-gray-900 truncate">
                              {room.otherUserFirstname} {room.otherUserLastname}
                            </h3>
                            {userState?.role === "merchant" ? (
                              <FaUser className="text-[#2D6A4F] text-xs" />
                            ) : (
                              <FaStore className="text-[#1B4332] text-xs" />
                            )}
                          </div>
                          <span className="text-xs text-gray-500 font-medium ml-2">
                            {formatTime(room.lastMessageAt)}
                          </span>
                        </div>

                        <p className="text-sm text-gray-600 truncate mb-2">
                          {room.lastMessage || "Start a conversation..."}
                        </p>

                        {/* Products Badge */}
                        {room.products && room.products.length > 0 && (
                          <div className="flex items-center space-x-2">
                            <span className="text-xs bg-emerald-100 text-[#1B4332] px-2 py-1 rounded-full font-medium">
                              {room.products.length} product{room.products.length !== 1 ? "s" : ""}
                            </span>
                          </div>
                        )}
                      </div>

                      {/* Unread Badge */}
                      {room.unreadCount > 0 && (
                        <motion.div
                          initial={{ scale: 0 }}
                          animate={{ scale: 1 }}
                          className="flex-shrink-0 bg-gradient-to-r from-[#1B4332] to-red-500 text-white text-xs font-bold rounded-full w-6 h-6 flex items-center justify-center shadow-lg"
                        >
                          {room.unreadCount > 9 ? "9+" : room.unreadCount}
                        </motion.div>
                      )}
                    </div>
                  </div>

                  {/* Hover Effect Border */}
                  <div className="h-1 bg-gradient-to-r from-[#1B4332] to-[#2D6A4F] transform scale-x-0 group-hover:scale-x-100 transition-transform origin-left"></div>
                </motion.div>
              ))}
            </AnimatePresence>
          </div>
        )}
      </div>
    </div>
  );
};

export default ChatList;
