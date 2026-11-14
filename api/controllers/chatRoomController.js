const asyncHandler = require("express-async-handler");
const chatRoomRepository = require("../repositories/chatRoomRepository");
const chatMessageRepository = require("../repositories/chatMessageRepository");
const productRepository = require("../repositories/productRepository");

const SYSTEM_ADMIN_DEFAULT_ID = "0ed7e4a4-7abe-457b-b840-69008542dae7";

/**
 * Start or get existing chat with merchant about a product
 * POST /api/chat/start
 */
const startChat = asyncHandler(async (req, res) => {
  let { merchantId, productId } = req.body;
  const customerId = req.user._id || req.user.id;

  if (productId) {
    const product = await productRepository.findById(productId);
    if (product && product.postedbyuserid) {
      merchantId = String(product.postedbyuserid);
    }
  }

  if (!merchantId) {
    merchantId = SYSTEM_ADMIN_DEFAULT_ID;
  }

  if (String(merchantId) === String(customerId)) {
    return res.status(400).json({ message: "You cannot start a chat with yourself" });
  }

  // Find or create chat room
  const room = await chatRoomRepository.findOrCreateRoom(customerId, merchantId);

  // Add product to room if specified
  if (productId) {
    await chatRoomRepository.addProductToRoom(room._id, productId, customerId);
  }

  res.status(200).json({
    success: true,
    message: "Chat started successfully",
    room,
  });
});

/**
 * Get all chat rooms for current user
 * GET /api/chat/rooms
 */
const getUserRooms = asyncHandler(async (req, res) => {
  const userId = req.user._id || req.user.id;
  console.log('🔍 Get rooms for user ID:', userId);
  console.log('🔍 User object:', { _id: req.user._id, id: req.user.id, email: req.user.email });
  
  const rooms = await chatRoomRepository.getRoomsByUser(userId);
  console.log('🔍 Found rooms:', rooms.length);
  
  res.status(200).json({
    success: true,
    rooms,
  });
});

/**
 * Get specific room details
 * GET /api/chat/rooms/:roomId
 */
const getRoomDetails = asyncHandler(async (req, res) => {
  const { roomId } = req.params;
  const userId = req.user._id || req.user.id;

  const room = await chatRoomRepository.getRoomById(roomId);

  if (!room) {
    return res.status(404).json({ message: "Chat room not found" });
  }

  // Verify user is part of this room
  if (room.customerId !== userId && room.merchantId !== userId) {
    return res.status(403).json({ message: "Access denied" });
  }

  // Get products in room
  const products = await chatRoomRepository.getProductsInRoom(roomId);

  res.status(200).json({
    success: true,
    room: {
      ...room,
      products,
    },
  });
});

/**
 * Add product to existing chat room
 * POST /api/chat/rooms/:roomId/products
 */
const addProductToChat = asyncHandler(async (req, res) => {
  const { roomId } = req.params;
  const { productId } = req.body;
  const userId = req.user._id || req.user.id;

  if (!productId) {
    return res.status(400).json({ message: "Product ID is required" });
  }

  const room = await chatRoomRepository.getRoomById(roomId);

  if (!room) {
    return res.status(404).json({ message: "Chat room not found" });
  }

  // Verify user is part of this room
  if (room.customerId !== userId && room.merchantId !== userId) {
    return res.status(403).json({ message: "Access denied" });
  }

  const roomProduct = await chatRoomRepository.addProductToRoom(roomId, productId, userId);

  res.status(200).json({
    success: true,
    message: "Product added to chat",
    roomProduct,
  });
});

/**
 * Block/Unblock chat room
 * PUT /api/chat/rooms/:roomId/block
 */
const toggleBlockRoom = asyncHandler(async (req, res) => {
  const { roomId } = req.params;
  const { isBlocked } = req.body;
  const userId = req.user._id || req.user.id;

  const room = await chatRoomRepository.getRoomById(roomId);

  if (!room) {
    return res.status(404).json({ message: "Chat room not found" });
  }

  // Verify user is part of this room
  if (room.customerId !== userId && room.merchantId !== userId) {
    return res.status(403).json({ message: "Access denied" });
  }

  const updatedRoom = await chatRoomRepository.updateRoomStatus(roomId, isBlocked, userId);

  res.status(200).json({
    success: true,
    message: isBlocked ? "Chat blocked" : "Chat unblocked",
    room: updatedRoom,
  });
});

/**
 * Get all rooms (Admin only)
 * GET /api/chat/admin/rooms
 */
const getAllRooms = asyncHandler(async (req, res) => {
  const { customerId, merchantId } = req.query;

  const rooms = await chatRoomRepository.getAllRooms({
    customerId,
    merchantId,
  });

  res.status(200).json({
    success: true,
    rooms,
  });
});

/**
 * Delete room (Admin only)
 * DELETE /api/chat/admin/rooms/:roomId
 */
const deleteRoom = asyncHandler(async (req, res) => {
  const { roomId } = req.params;

  await chatRoomRepository.deleteRoom(roomId);

  res.status(200).json({
    success: true,
    message: "Chat room deleted",
  });
});

module.exports = {
  startChat,
  getUserRooms,
  getRoomDetails,
  addProductToChat,
  toggleBlockRoom,
  getAllRooms,
  deleteRoom,
};
