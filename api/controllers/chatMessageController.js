const asyncHandler = require("express-async-handler");
const chatMessageRepository = require("../repositories/chatMessageRepository");
const chatRoomRepository = require("../repositories/chatRoomRepository");

/**
 * Send a message
 * POST /api/chat/messages
 */
const sendMessage = asyncHandler(async (req, res) => {
  const { roomId, messageText, productId, messageType, mediaUrl } = req.body;
  const senderId = req.user._id || req.user.id;

  if (!roomId || !messageText) {
    return res.status(400).json({ message: "Room ID and message text are required" });
  }

  // Verify user is part of room
  const room = await chatRoomRepository.getRoomById(roomId);
  if (!room) {
    return res.status(404).json({ message: "Chat room not found" });
  }

  if (String(room.customerId) !== String(senderId) && String(room.merchantId) !== String(senderId)) {
    return res.status(403).json({ message: "Access denied: You do not have permission to send messages in this chat" });
  }

  // Check if room is blocked
  if (room.isBlocked) {
    return res.status(403).json({ message: "This chat has been blocked" });
  }

  const message = await chatMessageRepository.sendMessage(
    roomId,
    senderId,
    messageText,
    productId,
    messageType || 'text',
    mediaUrl
  );

  // Emit socket event (handled in socket.io)
  if (req.app.get('io')) {
    const io = req.app.get('io');
    io.to(roomId).emit('new_message', message);
  }

  res.status(201).json({
    success: true,
    message,
  });
});

/**
 * Get messages in a room
 * GET /api/chat/messages/:roomId
 */
const getMessages = asyncHandler(async (req, res) => {
  const { roomId } = req.params;
  const { productId, limit, offset } = req.query;
  const userId = req.user._id || req.user.id;

  // Verify user is part of room
  const room = await chatRoomRepository.getRoomById(roomId);
  if (!room) {
    return res.status(404).json({ message: "Chat room not found" });
  }

  if (room.customerId !== userId && room.merchantId !== userId) {
    return res.status(403).json({ message: "Access denied" });
  }

  const messages = await chatMessageRepository.getMessagesByRoom(
    roomId,
    productId,
    parseInt(limit) || 50,
    parseInt(offset) || 0
  );

  res.status(200).json({
    success: true,
    messages,
  });
});

/**
 * Edit a message
 * PUT /api/chat/messages/:messageId
 */
const editMessage = asyncHandler(async (req, res) => {
  const { messageId } = req.params;
  const { messageText } = req.body;
  const userId = req.user._id;

  const message = await chatMessageRepository.getMessageById(messageId);

  if (!message) {
    return res.status(404).json({ message: "Message not found" });
  }

  if (message.senderId !== userId) {
    return res.status(403).json({ message: "You can only edit your own messages" });
  }

  const updatedMessage = await chatMessageRepository.updateMessage(messageId, messageText);

  // Emit socket event
  if (req.app.get('io')) {
    const io = req.app.get('io');
    io.to(message.roomId).emit('message_edited', updatedMessage);
  }

  res.status(200).json({
    success: true,
    message: updatedMessage,
  });
});

/**
 * Delete a message
 * DELETE /api/chat/messages/:messageId
 */
const deleteMessage = asyncHandler(async (req, res) => {
  const { messageId } = req.params;
  const userId = req.user._id;

  const message = await chatMessageRepository.getMessageById(messageId);

  if (!message) {
    return res.status(404).json({ message: "Message not found" });
  }

  if (message.senderId !== userId) {
    return res.status(403).json({ message: "You can only delete your own messages" });
  }

  await chatMessageRepository.deleteMessage(messageId);

  // Emit socket event
  if (req.app.get('io')) {
    const io = req.app.get('io');
    io.to(message.roomId).emit('message_deleted', { messageId });
  }

  res.status(200).json({
    success: true,
    message: "Message deleted",
  });
});

/**
 * Mark messages as read
 * POST /api/chat/messages/read
 */
const markMessagesAsRead = asyncHandler(async (req, res) => {
  const { roomId, productId } = req.body;
  const userId = req.user._id || req.user.id;

  if (!roomId) {
    return res.status(400).json({ message: "Room ID is required" });
  }

  await chatMessageRepository.markRoomAsRead(roomId, userId, productId);

  // Emit socket event for read receipts
  if (req.app.get('io')) {
    const io = req.app.get('io');
    io.to(roomId).emit('messages_read', { userId, productId });
  }

  res.status(200).json({
    success: true,
    message: "Messages marked as read",
  });
});

/**
 * Get unread count
 * GET /api/chat/unread
 */
const getUnreadCount = asyncHandler(async (req, res) => {
  const userId = req.user._id || req.user.id;

  const totalUnread = await chatMessageRepository.getTotalUnreadCount(userId);

  res.status(200).json({
    success: true,
    unreadCount: totalUnread,
  });
});

/**
 * Search messages
 * GET /api/chat/search
 */
const searchMessages = asyncHandler(async (req, res) => {
  const { q } = req.query;
  const userId = req.user._id || req.user.id;

  if (!q) {
    return res.status(400).json({ message: "Search query is required" });
  }

  const messages = await chatMessageRepository.searchMessages(userId, q);

  res.status(200).json({
    success: true,
    messages,
  });
});

module.exports = {
  sendMessage,
  getMessages,
  editMessage,
  deleteMessage,
  markMessagesAsRead,
  getUnreadCount,
  searchMessages,
};
