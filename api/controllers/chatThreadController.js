const asyncHandler = require("express-async-handler");
const chatThreadRepository = require("../repositories/chatThreadRepository");

const userIdFrom = (req) => String(req.user._id || req.user.id);

const isStaff = (req) => ["admin", "superAdmin"].includes(req.user?.role);

const accessError = (thread, userId, staff = false) => {
  if (!thread) {
    return { status: 404, message: "Chat thread not found" };
  }

  if (staff) {
    return null;
  }

  if (String(thread.customerId) !== userId && String(thread.merchantId) !== userId) {
    return { status: 403, message: "Access denied" };
  }

  return null;
};

const startThread = asyncHandler(async (req, res) => {
  const { merchantId, productId } = req.body;
  const customerId = userIdFrom(req);

  if (!merchantId || !productId) {
    return res.status(400).json({ message: "Merchant ID and product ID are required" });
  }

  if (String(merchantId) === customerId) {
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
  const thread = await chatThreadRepository.getThreadById(req.params.threadId, userId);
  const denied = accessError(thread, userId, isStaff(req));

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  res.status(200).json({ success: true, thread });
});

const getThreadMessages = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const thread = await chatThreadRepository.getThreadById(req.params.threadId);
  const denied = accessError(thread, userId, isStaff(req));

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  const messages = await chatThreadRepository.getMessages(
    thread._id,
    parseInt(req.query.limit, 10) || 100,
    parseInt(req.query.offset, 10) || 0,
    req.query.after || null
  );

  if (!isStaff(req)) {
    await chatThreadRepository.markThreadAsRead(thread._id, userId);
  }

  const io = req.app.get("io");
  if (io && !isStaff(req)) {
    const threadRoom = String(thread._id);
    io.to(threadRoom).emit("messages_read", {
      threadId: threadRoom,
      userId,
      readAt: new Date().toISOString(),
    });
    chatThreadRepository.getTotalUnreadCount(userId).then((unreadCount) => {
      io.to(`user_${String(userId)}`).emit("unread_count_updated", { unreadCount });
    });
  }

  res.status(200).json({ success: true, thread, messages });
});

const sendThreadMessage = asyncHandler(async (req, res) => {
  const userId = userIdFrom(req);
  const { messageText, messageType, mediaUrl } = req.body;
  const thread = await chatThreadRepository.getThreadById(req.params.threadId);
  const denied = accessError(thread, userId, isStaff(req));

  if (denied) {
    return res.status(denied.status).json({ message: denied.message });
  }

  if (isStaff(req)) {
    return res.status(403).json({ message: "Admins and SuperAdmins cannot send messages in customer-merchant chats" });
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

  const io = req.app.get("io");
  if (io) {
    const threadRoom = String(thread._id);
    io.to(threadRoom).emit("new_message", message);
    io.to(`user_${String(thread.customerId)}`).emit("new_message", message);
    io.to(`user_${String(thread.merchantId)}`).emit("new_message", message);

    const [customerThread, merchantThread, customerUnread, merchantUnread] = await Promise.all([
      chatThreadRepository.getThreadById(thread._id, thread.customerId),
      chatThreadRepository.getThreadById(thread._id, thread.merchantId),
      chatThreadRepository.getTotalUnreadCount(thread.customerId),
      chatThreadRepository.getTotalUnreadCount(thread.merchantId),
    ]);

    // Send direct updates to personal user rooms
    io.to(`user_${String(thread.customerId)}`).emit("thread_updated", { thread: customerThread, unreadCount: customerUnread });
    io.to(`user_${String(thread.customerId)}`).emit("unread_count_updated", { unreadCount: customerUnread });

    io.to(`user_${String(thread.merchantId)}`).emit("thread_updated", { thread: merchantThread, unreadCount: merchantUnread });
    io.to(`user_${String(thread.merchantId)}`).emit("unread_count_updated", { unreadCount: merchantUnread });

    // Also broadcast for general listeners
    io.emit("thread_updated", {
      threadId: thread._id,
      customerId: thread.customerId,
      merchantId: thread.merchantId,
      customerThread,
      merchantThread,
    });
    io.emit("unread_count_updated", {
      customerId: thread.customerId,
      merchantId: thread.merchantId,
      customerUnread,
      merchantUnread,
    });
  }

  res.status(201).json({ success: true, message });
});

const getMyChats = asyncHandler(async (req, res) => {
  const chats = await chatThreadRepository.getMyChats(
    userIdFrom(req),
    String(req.query.as || "").toLowerCase()
  );

  res.status(200).json({ success: true, chats });
});

const getProductThreads = asyncHandler(async (req, res) => {
  const threads = await chatThreadRepository.getProductThreadsWithUser(
    userIdFrom(req),
    req.params.otherUserId
  );

  res.status(200).json({ success: true, threads });
});

const getAdminChats = asyncHandler(async (req, res) => {
  const chats = await chatThreadRepository.getAdminChats();
  res.status(200).json({ success: true, chats });
});

const getAdminProductThreads = asyncHandler(async (req, res) => {
  const threads = await chatThreadRepository.getAdminProductThreads(
    req.params.otherUserId,
    req.query.merchantId || null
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
  sendThreadMessage,
  getMyChats,
  getAdminChats,
  getAdminProductThreads,
  getProductThreads,
  getUnreadCount,
  getChatStats,
};
