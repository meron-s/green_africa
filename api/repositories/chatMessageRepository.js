const db = require("../configure/wubFashionDB");
const { serializeRow, serializeRows } = require("../services/sqlHelpers");

/**
 * Chat Messages Repository
 * Manages messages, read status, and unread counts
 */

// Send a message
const sendMessage = async (roomId, senderId, messageText, productId = null, messageType = 'text', mediaUrl = null) => {
  const result = await db.query(
    `INSERT INTO chat_messages (room_id, sender_id, message_text, product_id, message_type, media_url)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING *`,
    [roomId, senderId, messageText, productId, messageType, mediaUrl]
  );

  return serializeRow(result.rows[0]);
};

// Get messages in a room
const getMessagesByRoom = async (roomId, productId = null, limit = 50, offset = 0) => {
  let query = `
    SELECT 
      cm.*,
      u.firstname as sender_firstname,
      u.lastname as sender_lastname,
      u.role as sender_role
    FROM chat_messages cm
    LEFT JOIN users u ON cm.sender_id = u.id
    WHERE cm.room_id = $1 AND cm.is_deleted = false
  `;

  const params = [roomId];

  if (productId) {
    params.push(productId);
    query += ` AND cm.product_id = $${params.length}`;
  }

  query += ` ORDER BY cm.created_at DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`;
  params.push(limit, offset);

  const result = await db.query(query, params);
  return serializeRows(result.rows).reverse(); // Return chronological order
};

// Get single message
const getMessageById = async (messageId) => {
  const result = await db.query(
    `SELECT * FROM chat_messages WHERE id = $1`,
    [messageId]
  );

  return serializeRow(result.rows[0]);
};

// Update message (edit)
const updateMessage = async (messageId, newText) => {
  const result = await db.query(
    `UPDATE chat_messages
     SET message_text = $1, edited_at = NOW(), updated_at = NOW()
     WHERE id = $2
     RETURNING *`,
    [newText, messageId]
  );

  return serializeRow(result.rows[0]);
};

// Delete message (soft delete)
const deleteMessage = async (messageId) => {
  const result = await db.query(
    `UPDATE chat_messages
     SET is_deleted = true, updated_at = NOW()
     WHERE id = $1
     RETURNING *`,
    [messageId]
  );

  return serializeRow(result.rows[0]);
};

// Mark message as delivered
const markAsDelivered = async (messageId, userId) => {
  const result = await db.query(
    `INSERT INTO message_read_status (message_id, user_id, is_delivered, delivered_at)
     VALUES ($1, $2, true, NOW())
     ON CONFLICT (message_id, user_id)
     DO UPDATE SET is_delivered = true, delivered_at = NOW()
     RETURNING *`,
    [messageId, userId]
  );

  return serializeRow(result.rows[0]);
};

// Mark message as read
const markAsRead = async (messageId, userId) => {
  const result = await db.query(
    `INSERT INTO message_read_status (message_id, user_id, is_delivered, is_read, delivered_at, read_at)
     VALUES ($1, $2, true, true, NOW(), NOW())
     ON CONFLICT (message_id, user_id)
     DO UPDATE SET is_delivered = true, is_read = true, delivered_at = NOW(), read_at = NOW()
     RETURNING *`,
    [messageId, userId]
  );

  return serializeRow(result.rows[0]);
};

// Mark all messages in room as delivered
const markRoomAsDelivered = async (roomId, userId) => {
  const query = `
    INSERT INTO message_read_status (message_id, user_id, is_delivered, delivered_at)
    SELECT cm.id, $2, true, NOW()
    FROM chat_messages cm
    WHERE cm.room_id = $1
      AND cm.sender_id != $2
      AND NOT EXISTS (
        SELECT 1 FROM message_read_status 
        WHERE message_id = cm.id AND user_id = $2
      )
  `;

  await db.query(query, [roomId, userId]);
  return { success: true };
};

// Mark all messages in room as read
const markRoomAsRead = async (roomId, userId, productId = null) => {
  let query = `
    UPDATE message_read_status mrs
    SET is_read = true, read_at = NOW()
    FROM chat_messages cm
    WHERE mrs.message_id = cm.id
      AND cm.room_id = $1
      AND mrs.user_id = $2
      AND mrs.is_read = false
  `;

  const params = [roomId, userId];

  if (productId) {
    params.push(productId);
    query += ` AND cm.product_id = $${params.length}`;
  }

  await db.query(query, params);

  // Reset unread count
  await db.query(
    `UPDATE unread_counts
     SET unread_count = 0, updated_at = NOW()
     WHERE room_id = $1 AND user_id = $2 AND ($3::UUID IS NULL OR product_id = $3)`,
    [roomId, userId, productId]
  );

  return { success: true };
};

// Get message read status
const getMessageReadStatus = async (messageId) => {
  const result = await db.query(
    `SELECT 
      mrs.*,
      u.firstname,
      u.lastname
     FROM message_read_status mrs
     LEFT JOIN users u ON mrs.user_id = u.id
     WHERE mrs.message_id = $1`,
    [messageId]
  );

  return serializeRows(result.rows);
};

// Get unread count for user in room
const getUnreadCount = async (roomId, userId, productId = null) => {
  const result = await db.query(
    `SELECT unread_count
     FROM unread_counts
     WHERE room_id = $1 AND user_id = $2 AND ($3::UUID IS NULL OR product_id = $3)`,
    [roomId, userId, productId]
  );

  return result.rows[0]?.unread_count || 0;
};

// Get total unread count for user (across all rooms)
const getTotalUnreadCount = async (userId) => {
  const result = await db.query(
    `SELECT COALESCE(SUM(unread_count), 0) as total_unread
     FROM unread_counts
     WHERE user_id = $1 AND product_id IS NULL`,
    [userId]
  );

  return parseInt(result.rows[0]?.total_unread || 0);
};

// Search messages
const searchMessages = async (userId, searchTerm) => {
  const result = await db.query(
    `SELECT 
      cm.*,
      cr.customer_id,
      cr.merchant_id,
      u.firstname as sender_firstname,
      u.lastname as sender_lastname
     FROM chat_messages cm
     JOIN chat_rooms cr ON cm.room_id = cr.id
     LEFT JOIN users u ON cm.sender_id = u.id
     WHERE (cr.customer_id = $1 OR cr.merchant_id = $1)
       AND cm.is_deleted = false
       AND cm.message_text ILIKE $2
     ORDER BY cm.created_at DESC
     LIMIT 50`,
    [userId, `%${searchTerm}%`]
  );

  return serializeRows(result.rows);
};

module.exports = {
  sendMessage,
  getMessagesByRoom,
  getMessageById,
  updateMessage,
  deleteMessage,
  markAsDelivered,
  markAsRead,
  markRoomAsDelivered,
  markRoomAsRead,
  getMessageReadStatus,
  getUnreadCount,
  getTotalUnreadCount,
  searchMessages,
};
