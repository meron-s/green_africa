const asyncHandler = require("express-async-handler");
const chatThreadRepository = require("../repositories/chatThreadRepository");
const productRepository = require("../repositories/productRepository");

const SYSTEM_ADMIN_DEFAULT_ID = "0ed7e4a4-7abe-457b-b840-69008542dae7";

const userIdFrom = (req) => String(req.user._id || req.user.id);
const isSuperAdminRole = (role) => String(role || "").toLowerCase() === "superadmin";

const accessError = (thread, userId, userRole) => {
  if (!thread) {
    return { status: 404, message: "Chat thread not found" };
  }

  // SuperAdmin has platform moderation / auditing access
  if (isSuperAdminRole(userRole)) {
    return null;
  }

  // Platform admin can manage customer inquiries; Customer can only access their own thread
  const isParticipant =
    String(thread.customerId) === String(userId) ||
    String(thread.merchantId) === String(userId) ||
    String(userRole || "").toLowerCase() === "admin";

  if (!isParticipant) {
    return { status: 403, message: "Access denied: You do not have permission to access this conversation" };
  }

  return null;
};

const startThread = asyncHandler(async (req, res) => {
  const { productId } = req.body;
  const customerId = userIdFrom(req);

  if (!productId) {
    return res.status(400).json({ message: "Product ID is required" });
  }

  // Always resolve the responsible Admin dynamically from product's postedbyuserid
  const product = await productRepository.findById(productId);
  if (!product) {
    return res.status(404).json({ message: "Product not found" });
  }

  const merchantId = String(product.postedbyuserid || SYSTEM_ADMIN_DEFAULT_ID);

  if (String(merchantId) === String(customerId)) {
    return res.status(400).json({ message: "You cannot start a chat with yourself" });
  }

  const thread = await chatThreadRepository.findOrCreateThread(
    customerId,
    merchantId,
    productId
  );

  res.status(200).json({ success: true, thread });
});

const getThread = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;
  const thread = await chatThreadRepository.getThreadById(req.params.threadId, userId);
  const denied = accessError(thread, userId, userRole);

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  res.status(200).json({ success: true, thread });
});

const getThreadMessages = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;
  const thread = await chatThreadRepository.getThreadById(req.params.threadId);
  const denied = accessError(thread, userId, userRole);

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  // If user is a participant (customer or responsible admin), mark incoming messages as read FIRST
  const isParticipant =
    String(thread.customerId) === String(userId) ||
    String(thread.merchantId) === String(userId) ||
    String(userRole || "").toLowerCase() === "admin";

  if (isParticipant) {
    await chatThreadRepository.markThreadAsRead(thread._id, userId);

    const io = req.app.get("io");
    if (io) {
      const threadRoom = String(thread._id);
      const readPayload = {
        threadId: threadRoom,
        userId,
        readAt: new Date().toISOString(),
      };
      io.to(threadRoom).emit("messages_read", readPayload);
      const otherUserId = String(thread.customerId) === String(userId) ? thread.merchantId : thread.customerId;
      io.to(`user_${String(otherUserId)}`).emit("messages_read", readPayload);

      Promise.all([
        chatThreadRepository.getTotalUnreadCount(userId),
        chatThreadRepository.getTotalUnreadCount(otherUserId),
      ]).then(([unreadUser, unreadOther]) => {
        io.to(`user_${String(userId)}`).emit("unread_count_updated", { unreadCount: unreadUser });
        io.to(`user_${String(otherUserId)}`).emit("unread_count_updated", { unreadCount: unreadOther });
      }).catch((e) => console.error("Error updating unread count:", e.message));
    }
  }

  // Fetch messages AFTER marking as read so returned messages reflect is_read = true
  const messages = await chatThreadRepository.getMessages(
    thread._id,
    parseInt(req.query.limit, 10) || 100,
    parseInt(req.query.offset, 10) || 0,
    req.query.after || null
  );

  res.status(200).json({ success: true, thread, messages });
});

const markThreadRead = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;
  const thread = await chatThreadRepository.getThreadById(req.params.threadId);
  const denied = accessError(thread, userId, userRole);

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  const isParticipant =
    String(thread.customerId) === String(userId) ||
    String(thread.merchantId) === String(userId) ||
    String(userRole || "").toLowerCase() === "admin";

  if (!isParticipant) {
    return res.status(200).json({ success: true, message: "Monitoring mode: no read status change" });
  }

  await chatThreadRepository.markThreadAsRead(thread._id, userId);

  const io = req.app.get("io");
  if (io) {
    const threadRoom = String(thread._id);
    const readPayload = {
      threadId: threadRoom,
      userId,
      readAt: new Date().toISOString(),
    };
    io.to(threadRoom).emit("messages_read", readPayload);
    const otherUserId = String(thread.customerId) === String(userId) ? thread.merchantId : thread.customerId;
    io.to(`user_${String(otherUserId)}`).emit("messages_read", readPayload);

    Promise.all([
      chatThreadRepository.getTotalUnreadCount(userId),
      chatThreadRepository.getTotalUnreadCount(otherUserId),
    ]).then(([unreadUser, unreadOther]) => {
      io.to(`user_${String(userId)}`).emit("unread_count_updated", { unreadCount: unreadUser });
      io.to(`user_${String(otherUserId)}`).emit("unread_count_updated", { unreadCount: unreadOther });
    }).catch((e) => console.error("Error updating unread count:", e.message));
  }

  res.status(200).json({ success: true, message: "Messages marked as read" });
});

const sendThreadMessage = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;
  const { messageText, messageType, mediaUrl } = req.body;
  const thread = await chatThreadRepository.getThreadById(req.params.threadId);
  const denied = accessError(thread, userId, userRole);

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  const isParticipant =
    String(thread.customerId) === String(userId) ||
    String(thread.merchantId) === String(userId) ||
    String(userRole || "").toLowerCase() === "admin";

  if (!isParticipant && isSuperAdminRole(userRole)) {
    return res.status(403).json({ message: "SuperAdmin is in monitoring mode and cannot send messages directly in this conversation." });
  }

  if (thread.isBlocked) {
    return res.status(403).json({ message: "This chat has been blocked" });
  }

  const text = String(messageText || "").trim();
  if (!text) {
    return res.status(400).json({ message: "Message text is required" });
  }

  const message = await chatThreadRepository.sendMessage(
    thread._id,
    userId,
    text,
    messageType || "text",
    mediaUrl || null
  );

  console.log(`💬 [REST Chat] Message sent in thread ${thread._id} by user ${userId} (${userRole}): "${text.slice(0, 30)}"`);

  const io = req.app.get("io");
  if (io) {
    const threadRoom = String(thread._id);
    io.to(threadRoom).emit("new_message", message);
    io.to(`user_${String(thread.customerId)}`).emit("new_message", message);
    io.to(`user_${String(thread.merchantId)}`).emit("new_message", message);
    console.log(`📡 [Chat Broadcast] Emitted new_message to thread:${threadRoom}, customer:${thread.customerId}, merchant:${thread.merchantId}`);

    const [customerThread, merchantThread, customerUnread, merchantUnread] = await Promise.all([
      chatThreadRepository.getThreadById(thread._id, thread.customerId),
      chatThreadRepository.getThreadById(thread._id, thread.merchantId),
      chatThreadRepository.getTotalUnreadCount(thread.customerId),
      chatThreadRepository.getTotalUnreadCount(thread.merchantId),
    ]);

    // Send direct updates exclusively to personal participant user rooms
    io.to(`user_${String(thread.customerId)}`).emit("thread_updated", { thread: customerThread, unreadCount: customerUnread });
    io.to(`user_${String(thread.customerId)}`).emit("unread_count_updated", { unreadCount: customerUnread });

    io.to(`user_${String(thread.merchantId)}`).emit("thread_updated", { thread: merchantThread, unreadCount: merchantUnread });
    io.to(`user_${String(thread.merchantId)}`).emit("unread_count_updated", { unreadCount: merchantUnread });
  }

  res.status(201).json({ success: true, message });
});

const getMyChats = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;
  const asRole = String(req.query.as || "").toLowerCase();

  // If user is Admin, they access their chats as the publishing admin (merchant role in schema)
  const effectiveRole = userRole === "admin" ? "merchant" : asRole;

  const chats = await chatThreadRepository.getMyChats(
    userId,
    effectiveRole
  );

  res.status(200).json({ success: true, chats });
});

const getProductThreads = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const otherUserId = req.params.otherUserId;

  const threads = await chatThreadRepository.getProductThreadsWithUser(
    userId,
    otherUserId
  );

  res.status(200).json({ success: true, threads });
});

const getAdminChats = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;

  // SuperAdmin sees all chats for platform-level monitoring
  if (isSuperAdminRole(userRole)) {
    const chats = await chatThreadRepository.getAdminChats();
    return res.status(200).json({ success: true, chats });
  }

  // Publishing Admin strictly sees ONLY conversations for products they published
  const chats = await chatThreadRepository.getMyChats(userId, "merchant");
  res.status(200).json({ success: true, chats });
});

const getAdminProductThreads = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const userRole = req.user?.role;
  const customerId = req.params.otherUserId;

  // SuperAdmin can inspect all product threads with optional merchantId filter
  if (isSuperAdminRole(userRole)) {
    const threads = await chatThreadRepository.getAdminProductThreads(
      customerId,
      req.query.merchantId || null
    );
    return res.status(200).json({ success: true, threads });
  }

  // Regular Admin is STRICTLY locked to their own published products
  const threads = await chatThreadRepository.getAdminProductThreads(
    customerId,
    userId
  );
  res.status(200).json({ success: true, threads });
});

const getUnreadCount = asyncHandler(async (req, res) => {
  const unreadCount = await chatThreadRepository.getTotalUnreadCount(userIdFrom(req));

  res.status(200).json({ success: true, unreadCount });
});

const getChatStats = asyncHandler(async (req, res) => {
  const stats = await chatThreadRepository.getChatStats();
  res.status(200).json({ success: true, stats });
});

module.exports = {
  startThread,
  getThread,
  getThreadMessages,
  markThreadRead,
  sendThreadMessage,
  getMyChats,
  getAdminChats,
  getAdminProductThreads,
  getProductThreads,
  getUnreadCount,
  getChatStats,
};
