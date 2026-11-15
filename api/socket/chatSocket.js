/**
 * Socket.IO Chat Handler
 * Manages real-time chat events
 */

const jwt = require("jsonwebtoken");
const chatMessageRepository = require("../repositories/chatMessageRepository");
const chatRoomRepository = require("../repositories/chatRoomRepository");
const chatThreadRepository = require("../repositories/chatThreadRepository");
const userRepository = require("../repositories/userRepository");

const isSuperAdminRole = (role) => String(role || "").toLowerCase() === "superadmin";

const canAccessThread = (thread, userId, role) => {
  if (!thread) return false;
  const normalizedRole = String(role || "").toLowerCase();
  if (normalizedRole === "superadmin" || normalizedRole === "admin") return true;
  return String(thread.customerId) === String(userId) || String(thread.merchantId) === String(userId);
};

// Store online users
const onlineUsers = new Map(); // userId -> socketId

const emitToUser = (io, userId, event, payload) => {
  if (!userId) return;
  io.to(`user_${String(userId)}`).emit(event, payload);
  const socketId = onlineUsers.get(String(userId));
  if (socketId) {
    io.to(socketId).emit(event, payload);
  }
};

const emitThreadState = async (io, threadId, userId) => {
  const [thread, unreadCount] = await Promise.all([
    chatThreadRepository.getThreadById(threadId, userId),
    chatThreadRepository.getTotalUnreadCount(userId),
  ]);

  emitToUser(io, userId, "thread_updated", { thread, unreadCount });
  emitToUser(io, userId, "unread_count_updated", { unreadCount });
};

/**
 * Initialize Socket.IO for chat
 */
function initializeChatSocket(io) {
  // Middleware: Authenticate socket connections
  io.use(async (socket, next) => {
    try {
      let token = socket.handshake.auth?.token || socket.handshake.headers?.authorization;
      if (token && typeof token === "string" && token.startsWith("Bearer ")) {
        token = token.slice(7);
      }

      if (!token) {
        return next(new Error("Authentication error: No token provided"));
      }

      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      const userId = decoded.userId || decoded.id || decoded._id;

      if (!userId) {
        return next(new Error("Authentication error: Invalid token payload"));
      }

      socket.userId = String(userId);
      try {
        const user = await userRepository.findById(userId);
        socket.userRole = user?.role || decoded.role;
      } catch (error) {
        socket.userRole = decoded.role;
      }

      next();
    } catch (error) {
      console.error("Socket authentication error:", error.message);
      next(new Error("Authentication error: Invalid token"));
    }
  });

  // Handle socket connections
  io.on("connection", (socket) => {
    console.log(`✅ User connected: ${socket.userId} (${socket.id})`);

    // Store user as online
    onlineUsers.set(socket.userId, socket.id);
    socket.join(`user_${socket.userId}`);

    // Broadcast user online status
    socket.broadcast.emit("user_online", { userId: socket.userId });

    // Send current online users to newly connected user
    socket.emit("online_users", Array.from(onlineUsers.keys()));

    // ============================================
    // THREAD-BASED CHAT EVENTS (admin-react + Flutter)
    // ============================================
    socket.on("join_thread", async ({ threadId }) => {
      try {
        const thread = await chatThreadRepository.getThreadById(threadId);

        if (!thread) {
          socket.emit("chat_error", { message: "Thread not found" });
          return;
        }

        if (!canAccessThread(thread, socket.userId, socket.userRole)) {
          socket.emit("chat_error", { message: "Access denied to this thread" });
          return;
        }

        socket.join(threadId);
        const isParticipant =
          String(thread.customerId) === String(socket.userId) ||
          String(thread.merchantId) === String(socket.userId) ||
          String(socket.userRole || "").toLowerCase() === "admin";

        if (isParticipant) {
          await chatThreadRepository.markThreadAsRead(threadId, socket.userId);

          const readPayload = {
            threadId,
            userId: socket.userId,
            readAt: new Date().toISOString(),
          };
          io.to(threadId).emit("messages_read", readPayload);
          const otherUserId = String(thread.customerId) === String(socket.userId) ? thread.merchantId : thread.customerId;
          emitToUser(io, otherUserId, "messages_read", readPayload);

          await Promise.all([
            emitThreadState(io, threadId, socket.userId),
            emitThreadState(io, threadId, otherUserId),
          ]);
        }
        socket.emit("joined_thread", { threadId, success: true });
      } catch (error) {
        console.error("Error joining thread:", error);
        socket.emit("chat_error", { message: "Failed to join thread" });
      }
    });

    socket.on("leave_thread", ({ threadId }) => {
      socket.leave(threadId);
    });

    socket.on("send_thread_message", async ({ threadId, messageText, messageType, mediaUrl }, callback) => {
      try {
        const thread = await chatThreadRepository.getThreadById(threadId);

        if (!thread) {
          socket.emit("chat_error", { message: "Thread not found" });
          if (callback) callback({ success: false, message: "Thread not found" });
          return;
        }

        if (!canAccessThread(thread, socket.userId, socket.userRole)) {
          socket.emit("chat_error", { message: "Access denied" });
          if (callback) callback({ success: false, message: "Access denied" });
          return;
        }

        const isParticipant =
          String(thread.customerId) === String(socket.userId) ||
          String(thread.merchantId) === String(socket.userId) ||
          String(socket.userRole || "").toLowerCase() === "admin";

        if (!isParticipant && isSuperAdminRole(socket.userRole)) {
          socket.emit("chat_error", { message: "SuperAdmin is in monitoring mode and cannot send messages directly in this conversation." });
          if (callback) callback({ success: false, message: "SuperAdmin is in monitoring mode" });
          return;
        }

        if (!isParticipant) {
          socket.emit("chat_error", { message: "Access denied: You do not own this conversation" });
          if (callback) callback({ success: false, message: "Access denied" });
          return;
        }

        if (thread.isBlocked) {
          socket.emit("chat_error", { message: "This chat has been blocked" });
          if (callback) callback({ success: false, message: "This chat has been blocked" });
          return;
        }

        const text = String(messageText || "").trim();
        if (!text) {
          if (callback) callback({ success: false, message: "Message text is required" });
          return;
        }

        const message = await chatThreadRepository.sendMessage(
          threadId,
          socket.userId,
          text,
          messageType || "text",
          mediaUrl || null
        );

        console.log(`💬 [Socket Chat] Message sent in thread ${threadId} by user ${socket.userId} (${socket.userRole}): "${text.slice(0, 30)}"`);

        io.to(threadId).emit("new_message", message);
        emitToUser(io, thread.customerId, "new_message", message);
        emitToUser(io, thread.merchantId, "new_message", message);
        console.log(`📡 [Socket Broadcast] Emitted new_message to thread:${threadId}, customer:${thread.customerId}, merchant:${thread.merchantId}`);

        await Promise.all([
          emitThreadState(io, threadId, thread.customerId),
          emitThreadState(io, threadId, thread.merchantId),
        ]);

        if (callback) callback({ success: true, message });
      } catch (error) {
        console.error("Error sending thread message:", error);
        socket.emit("chat_error", { message: "Failed to send message" });
        if (callback) callback({ success: false, message: "Failed to send message" });
      }
    });

    socket.on("mark_thread_read", async ({ threadId }) => {
      try {
        const thread = await chatThreadRepository.getThreadById(threadId);

        if (!thread) {
          socket.emit("chat_error", { message: "Thread not found" });
          return;
        }

        if (!canAccessThread(thread, socket.userId, socket.userRole)) {
          socket.emit("chat_error", { message: "Access denied" });
          return;
        }

        const isParticipant =
          String(thread.customerId) === String(socket.userId) ||
          String(thread.merchantId) === String(socket.userId) ||
          String(socket.userRole || "").toLowerCase() === "admin";

        if (!isParticipant) {
          // SuperAdmin in monitoring mode should not mark messages as read
          return;
        }

        await chatThreadRepository.markThreadAsRead(threadId, socket.userId);

        const readPayload = {
          threadId,
          userId: socket.userId,
          readAt: new Date().toISOString(),
        };
        io.to(threadId).emit("messages_read", readPayload);
        const otherUserId = String(thread.customerId) === String(socket.userId) ? thread.merchantId : thread.customerId;
        emitToUser(io, otherUserId, "messages_read", readPayload);

        await Promise.all([
          emitThreadState(io, threadId, thread.customerId),
          emitThreadState(io, threadId, thread.merchantId),
        ]);
      } catch (error) {
        console.error("Error marking thread read:", error);
        socket.emit("chat_error", { message: "Failed to mark messages as read" });
      }
    });

    // ============================================
    // JOIN ROOM
    // ============================================
    socket.on("join_room", async ({ roomId }) => {
      try {
        // Verify user has access to this room
        const room = await chatRoomRepository.getRoomById(roomId);

        if (!room) {
          socket.emit("error", { message: "Room not found" });
          return;
        }

        if (String(room.customerId) !== socket.userId && String(room.merchantId) !== socket.userId) {
          socket.emit("error", { message: "Access denied to this room" });
          return;
        }

        // Join the room
        socket.join(roomId);
        console.log(`📥 User ${socket.userId} joined room ${roomId}`);

        // Notify others in room
        socket.to(roomId).emit("user_joined_room", {
          userId: socket.userId,
          roomId,
        });

        // Mark messages as delivered
        await chatMessageRepository.markRoomAsDelivered(roomId, socket.userId);

        socket.emit("joined_room", { roomId, success: true });
      } catch (error) {
        console.error("Error joining room:", error);
        socket.emit("error", { message: "Failed to join room" });
      }
    });

    // ============================================
    // LEAVE ROOM
    // ============================================
    socket.on("leave_room", ({ roomId }) => {
      socket.leave(roomId);
      console.log(`📤 User ${socket.userId} left room ${roomId}`);

      socket.to(roomId).emit("user_left_room", {
        userId: socket.userId,
        roomId,
      });
    });

    // ============================================
    // SEND MESSAGE (Real-time alternative to REST API)
    // ============================================
    socket.on("send_message", async ({ roomId, messageText, productId, messageType, mediaUrl }) => {
      try {
        // Verify room access
        const room = await chatRoomRepository.getRoomById(roomId);

        if (!room) {
          socket.emit("error", { message: "Room not found" });
          return;
        }

        if (String(room.customerId) !== socket.userId && String(room.merchantId) !== socket.userId) {
          socket.emit("error", { message: "Access denied" });
          return;
        }

        if (room.isBlocked) {
          socket.emit("error", { message: "This chat has been blocked" });
          return;
        }

        // Save message to database
        const message = await chatMessageRepository.sendMessage(
          roomId,
          socket.userId,
          messageText,
          productId,
          messageType || "text",
          mediaUrl
        );

        // Broadcast to all users in room (including sender)
        io.to(roomId).emit("new_message", message);

        // Emit to other user even if they're not in the room (for notification)
        const otherUserId = String(room.customerId) === socket.userId ? room.merchantId : room.customerId;
        const otherUserSocketId = onlineUsers.get(String(otherUserId));

        if (otherUserSocketId) {
          io.to(otherUserSocketId).emit("new_message_notification", {
            roomId,
            message,
            unreadCount: await chatMessageRepository.getUnreadCount(roomId, otherUserId),
          });
        }

        console.log(`💬 Message sent in room ${roomId} by ${socket.userId}`);
      } catch (error) {
        console.error("Error sending message:", error);
        socket.emit("error", { message: "Failed to send message" });
      }
    });

    // ============================================
    // TYPING INDICATOR
    // ============================================
    socket.on("typing", ({ roomId, isTyping }) => {
      socket.to(roomId).emit("user_typing", {
        userId: socket.userId,
        roomId,
        isTyping,
      });
    });

    // ============================================
    // MARK AS READ
    // ============================================
    socket.on("mark_read", async ({ roomId, productId }) => {
      try {
        await chatMessageRepository.markRoomAsRead(roomId, socket.userId, productId);

        // Notify sender that messages were read
        socket.to(roomId).emit("messages_read", {
          userId: socket.userId,
          roomId,
          productId,
        });

        console.log(`✓ Messages marked as read in room ${roomId} by ${socket.userId}`);
      } catch (error) {
        console.error("Error marking messages as read:", error);
        socket.emit("error", { message: "Failed to mark messages as read" });
      }
    });

    // ============================================
    // EDIT MESSAGE
    // ============================================
    socket.on("edit_message", async ({ messageId, newText }) => {
      try {
        const message = await chatMessageRepository.getMessageById(messageId);

        if (!message) {
          socket.emit("error", { message: "Message not found" });
          return;
        }

        if (String(message.senderId) !== socket.userId) {
          socket.emit("error", { message: "Can only edit your own messages" });
          return;
        }

        const updatedMessage = await chatMessageRepository.updateMessage(messageId, newText);

        // Broadcast to all in room
        io.to(message.roomId).emit("message_edited", updatedMessage);
      } catch (error) {
        console.error("Error editing message:", error);
        socket.emit("error", { message: "Failed to edit message" });
      }
    });

    // ============================================
    // DELETE MESSAGE
    // ============================================
    socket.on("delete_message", async ({ messageId }) => {
      try {
        const message = await chatMessageRepository.getMessageById(messageId);

        if (!message) {
          socket.emit("error", { message: "Message not found" });
          return;
        }

        if (String(message.senderId) !== socket.userId) {
          socket.emit("error", { message: "Can only delete your own messages" });
          return;
        }

        await chatMessageRepository.deleteMessage(messageId);

        // Broadcast to all in room
        io.to(message.roomId).emit("message_deleted", { messageId });
      } catch (error) {
        console.error("Error deleting message:", error);
        socket.emit("error", { message: "Failed to delete message" });
      }
    });

    // ============================================
    // DISCONNECT
    // ============================================
    socket.on("disconnect", () => {
      console.log(`❌ User disconnected: ${socket.userId} (${socket.id})`);

      // Remove from online users
      onlineUsers.delete(socket.userId);

      // Broadcast user offline status
      socket.broadcast.emit("user_offline", { userId: socket.userId });
    });

    // ============================================
    // ERROR HANDLING
    // ============================================
    socket.on("error", (error) => {
      console.error("Socket error:", error);
    });
  });

  console.log("🚀 Chat Socket.IO initialized");
}

/**
 * Get online users count
 */
function getOnlineUsersCount() {
  return onlineUsers.size;
}

/**
 * Check if user is online
 */
function isUserOnline(userId) {
  return onlineUsers.has(userId);
}

/**
 * Get socket ID for user
 */
function getUserSocketId(userId) {
  return onlineUsers.get(userId);
}

module.exports = {
  initializeChatSocket,
  getOnlineUsersCount,
  isUserOnline,
  getUserSocketId,
};
