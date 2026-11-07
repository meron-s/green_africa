const db = require("../configure/wubFashionDB");
const { serializeRow, serializeRows } = require("../services/sqlHelpers");

/**
 * Chat Rooms Repository
 * Manages chat rooms between customers and merchants
 */

// Find or create a chat room between customer and merchant
const findOrCreateRoom = async (customerId, merchantId) => {
  // Try to find existing room
  const findResult = await db.query(
    `SELECT * FROM chat_rooms 
     WHERE customer_id = $1 AND merchant_id = $2`,
    [customerId, merchantId]
  );

  if (findResult.rows.length > 0) {
    return serializeRow(findResult.rows[0]);
  }

  // Create new room
  const createResult = await db.query(
    `INSERT INTO chat_rooms (customer_id, merchant_id)
     VALUES ($1, $2)
     RETURNING *`,
    [customerId, merchantId]
  );

  return serializeRow(createResult.rows[0]);
};

// Get all rooms for a user (customer or merchant)
const getRoomsByUser = async (userId) => {
  const result = await db.query(
    `SELECT 
      cr.*,
      CASE 
        WHEN cr.customer_id = $1 THEN u_merchant.firstname
        ELSE u_customer.firstname
      END as other_user_firstname,
      CASE 
        WHEN cr.customer_id = $1 THEN u_merchant.lastname
        ELSE u_customer.lastname
      END as other_user_lastname,
      CASE 
        WHEN cr.customer_id = $1 THEN cr.merchant_id
        ELSE cr.customer_id
      END as other_user_id,
      (SELECT message_text FROM chat_messages WHERE room_id = cr.id ORDER BY created_at DESC LIMIT 1) as last_message,
      (SELECT COALESCE(SUM(unread_count), 0) FROM unread_counts WHERE room_id = cr.id AND user_id = $1) as unread_count
     FROM chat_rooms cr
     LEFT JOIN users u_customer ON cr.customer_id = u_customer.id
     LEFT JOIN users u_merchant ON cr.merchant_id = u_merchant.id
     WHERE (cr.customer_id = $1 OR cr.merchant_id = $1)
       AND cr.is_active = true
     ORDER BY cr.last_message_at DESC NULLS LAST`,
    [userId]
  );

  return serializeRows(result.rows);
};

// Get room by ID
const getRoomById = async (roomId) => {
  const result = await db.query(
    `SELECT * FROM chat_rooms WHERE id = $1`,
    [roomId]
  );

  return serializeRow(result.rows[0]);
};

// Add product to chat room
const addProductToRoom = async (roomId, productId, addedBy) => {
  const result = await db.query(
    `INSERT INTO chat_room_products (room_id, product_id, added_by)
     VALUES ($1, $2, $3)
     ON CONFLICT (room_id, product_id) DO NOTHING
     RETURNING *`,
    [roomId, productId, addedBy]
  );

  return serializeRow(result.rows[0]);
};

// Get products in a room
const getProductsInRoom = async (roomId) => {
  const result = await db.query(
    `SELECT 
      crp.*,
      p.title as product_title,
      p.price as product_price,
      p.images as product_images,
      (SELECT unread_count FROM unread_counts WHERE room_id = crp.room_id AND product_id = crp.product_id LIMIT 1) as unread_count
     FROM chat_room_products crp
     LEFT JOIN products p ON crp.product_id = p.id
     WHERE crp.room_id = $1 AND crp.is_active = true
     ORDER BY crp.added_at DESC`,
    [roomId]
  );

  return serializeRows(result.rows);
};

// Block/unblock room
const updateRoomStatus = async (roomId, isBlocked, blockedBy) => {
  const result = await db.query(
    `UPDATE chat_rooms
     SET is_blocked = $1, blocked_by = $2, blocked_at = $3, updated_at = NOW()
     WHERE id = $4
     RETURNING *`,
    [isBlocked, blockedBy, isBlocked ? new Date() : null, roomId]
  );

  return serializeRow(result.rows[0]);
};

// Get all rooms (Admin)
const getAllRooms = async (filters = {}) => {
  let query = `
    SELECT 
      cr.*,
      u_customer.firstname as customer_firstname,
      u_customer.lastname as customer_lastname,
      u_merchant.firstname as merchant_firstname,
      u_merchant.lastname as merchant_lastname,
      (SELECT COUNT(*) FROM chat_messages WHERE room_id = cr.id) as message_count
    FROM chat_rooms cr
    LEFT JOIN users u_customer ON cr.customer_id = u_customer.id
    LEFT JOIN users u_merchant ON cr.merchant_id = u_merchant.id
    WHERE 1=1
  `;

  const params = [];

  if (filters.customerId) {
    params.push(filters.customerId);
    query += ` AND cr.customer_id = $${params.length}`;
  }

  if (filters.merchantId) {
    params.push(filters.merchantId);
    query += ` AND cr.merchant_id = $${params.length}`;
  }

  query += ` ORDER BY cr.last_message_at DESC NULLS LAST`;

  const result = await db.query(query, params);
  return serializeRows(result.rows);
};

// Delete room (soft delete)
const deleteRoom = async (roomId) => {
  const result = await db.query(
    `UPDATE chat_rooms SET is_active = false, updated_at = NOW() WHERE id = $1 RETURNING *`,
    [roomId]
  );

  return serializeRow(result.rows[0]);
};

module.exports = {
  findOrCreateRoom,
  getRoomsByUser,
  getRoomById,
  addProductToRoom,
  getProductsInRoom,
  updateRoomStatus,
  getAllRooms,
  deleteRoom,
};
