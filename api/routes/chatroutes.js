/**
 * Chat Routes - New Product-Based Chat System
 * All endpoints for chat rooms, messages, and notifications
 */

const express = require("express");
const router = express.Router();
const { authMiddleware, isAdmin, isSuperAdminOrAdmin } = require("../middlewares/authMiddleware");

// Import controllers
const chatRoomController = require("../controllers/chatRoomController");
const chatMessageController = require("../controllers/chatMessageController");
const chatThreadController = require("../controllers/chatThreadController");

// ============================================
// PRODUCT THREAD ROUTES (admin-react + Flutter)
// ============================================

router.post("/thread/start", authMiddleware, chatThreadController.startThread);
router.get("/thread/:threadId/messages", authMiddleware, chatThreadController.getThreadMessages);
router.post("/thread/:threadId/message", authMiddleware, chatThreadController.sendThreadMessage);
router.put("/thread/:threadId/read", authMiddleware, chatThreadController.markThreadRead);
router.post("/thread/:threadId/read", authMiddleware, chatThreadController.markThreadRead);
router.get("/thread/:threadId", authMiddleware, chatThreadController.getThread);
router.get("/my-chats", authMiddleware, chatThreadController.getMyChats);
router.get("/admin/chats", authMiddleware, isSuperAdminOrAdmin, chatThreadController.getAdminChats);
router.get("/admin/stats", authMiddleware, isSuperAdminOrAdmin, chatThreadController.getChatStats);
router.get("/admin/products/:otherUserId", authMiddleware, isSuperAdminOrAdmin, chatThreadController.getAdminProductThreads);
router.get("/products/:otherUserId", authMiddleware, chatThreadController.getProductThreads);
router.get("/unread-count", authMiddleware, chatThreadController.getUnreadCount);

// ============================================
// CHAT ROOM ROUTES (Authentication required)
// ============================================

// Start or get existing chat with merchant about a product
router.post("/start", authMiddleware, chatRoomController.startChat);

// Get all chat rooms for current user
router.get("/rooms", authMiddleware, chatRoomController.getUserRooms);

// Get specific room details with products list
router.get("/rooms/:roomId", authMiddleware, chatRoomController.getRoomDetails);

// Add product to existing chat room
router.post("/rooms/:roomId/products", authMiddleware, chatRoomController.addProductToChat);

// Block/unblock chat room
router.put("/rooms/:roomId/block", authMiddleware, chatRoomController.toggleBlockRoom);

// ============================================
// MESSAGE ROUTES (Authentication required)
// ============================================

// Send a message
router.post("/messages", authMiddleware, chatMessageController.sendMessage);

// Get messages in a room (optionally filtered by product)
router.get("/messages/:roomId", authMiddleware, chatMessageController.getMessages);

// Edit a message
router.put("/messages/:messageId", authMiddleware, chatMessageController.editMessage);

// Delete a message
router.delete("/messages/:messageId", authMiddleware, chatMessageController.deleteMessage);

// Mark messages as read
router.post("/messages/read", authMiddleware, chatMessageController.markMessagesAsRead);

// Get total unread count for current user
router.get("/unread", authMiddleware, chatMessageController.getUnreadCount);

// Search messages
router.get("/search", authMiddleware, chatMessageController.searchMessages);

// ============================================
// ADMIN ROUTES (Admin only)
// ============================================

// Get all rooms (admin monitoring)
router.get("/admin/rooms", authMiddleware, isAdmin, chatRoomController.getAllRooms);

// Delete room (admin action)
router.delete("/admin/rooms/:roomId", authMiddleware, isAdmin, chatRoomController.deleteRoom);

module.exports = router;
