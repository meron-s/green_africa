const db = require("../configure/wubFashionDB");
const sqlHelpers = require("../services/sqlHelpers");

const firstPicture = (value) => {
  if (Array.isArray(value)) return value.length ? String(value[0]) : null;
  if (value && typeof value === "object" && value.url) return String(value.url);
  return value ? String(value) : null;
};

const normalizePictures = (row) => {
  if (!row) return row;

  for (const key of ["otherUserPicture", "merchantPicture", "customerPicture"]) {
    if (key in row) row[key] = firstPicture(row[key]);
  }

  return row;
};

const serializeRow = (row) => normalizePictures(sqlHelpers.serializeRow(row));
const serializeRows = (rows) => sqlHelpers.serializeRows(rows).map(normalizePictures);

const THREAD_SELECT = `
  ct.*,
  p.title AS product_title,
  p.price AS product_price,
  p.images AS product_images,
  u_m.firstname AS merchant_firstname,
  u_m.lastname AS merchant_lastname,
  u_m.profile_picture AS merchant_picture,
  u_c.firstname AS customer_firstname,
  u_c.lastname AS customer_lastname,
  u_c.profile_picture AS customer_picture
`;

const THREAD_JOINS = `
  FROM chat_threads ct
  LEFT JOIN products p ON p.id = ct.product_id
  LEFT JOIN users u_m ON u_m.id = ct.merchant_id
  LEFT JOIN users u_c ON u_c.id = ct.customer_id
`;

const unreadForUserSql = (userParam) => `
  (
    SELECT COUNT(*)::int
    FROM chat_messages cm
    WHERE cm.thread_id = ct.id
      AND cm.is_deleted = false
      AND cm.is_read = false
      AND cm.sender_id <> ${userParam}
  )
`;

const findOrCreateThread = async (customerId, merchantId, productId) => {
  // Check if thread already exists for this customer and product
  const existing = await db.query(
    `SELECT id, merchant_id FROM chat_threads
     WHERE customer_id = $1 AND product_id = $2
     ORDER BY updated_at DESC
     LIMIT 1`,
    [customerId, productId]
  );

  if (existing.rows.length > 0) {
    const threadId = existing.rows[0].id;
    if (String(existing.rows[0].merchant_id) !== String(merchantId)) {
      // Re-align thread with current product owner
      await db.query(
        `UPDATE chat_threads
         SET merchant_id = $1, is_active = true, updated_at = NOW()
         WHERE id = $2`,
        [merchantId, threadId]
      );
    }
    return getThreadById(threadId, customerId);
  }

  const inserted = await db.query(
    `INSERT INTO chat_threads (customer_id, merchant_id, product_id)
     VALUES ($1, $2, $3)
     ON CONFLICT (customer_id, merchant_id, product_id)
     DO UPDATE SET is_active = true, updated_at = NOW()
     RETURNING id`,
    [customerId, merchantId, productId]
  );

  return getThreadById(inserted.rows[0].id, customerId);
};

const getThreadById = async (threadId, userId = null) => {
  const params = [threadId];
  let unreadSql = "0::int";

  if (userId) {
    params.push(userId);
    unreadSql = unreadForUserSql("$2");
  }

  const result = await db.query(
    `SELECT ${THREAD_SELECT}, ${unreadSql} AS unread_count
     ${THREAD_JOINS}
     WHERE ct.id = $1
     LIMIT 1`,
    params
  );

  return serializeRow(result.rows[0]);
};

const getMyChats = async (userId, asRole) => {
  const roleFilter =
    asRole === "merchant"
      ? "ct.merchant_id = $1"
      : asRole === "customer"
        ? "ct.customer_id = $1"
        : "(ct.customer_id = $1 OR ct.merchant_id = $1)";

  const result = await db.query(
    `WITH my_threads AS (
       SELECT
         ct.*,
         CASE WHEN ct.merchant_id = $1 THEN ct.customer_id ELSE ct.merchant_id END AS other_user_id,
         ${unreadForUserSql("$1")} AS unread_count
       FROM chat_threads ct
       WHERE ct.is_active = true AND ${roleFilter}
     ),
     latest AS (
       SELECT DISTINCT ON (other_user_id)
         other_user_id, last_message_text, last_message_at
       FROM my_threads
       ORDER BY other_user_id, last_message_at DESC NULLS LAST
     )
     SELECT
       mt.other_user_id,
       mt.merchant_id,
       u.firstname AS other_user_firstname,
       u.lastname AS other_user_lastname,
       u.profile_picture AS other_user_picture,
       COUNT(*)::int AS thread_count,
       COALESCE(SUM(mt.unread_count), 0)::int AS unread_count,
       l.last_message_text,
       l.last_message_at
     FROM my_threads mt
     JOIN latest l ON l.other_user_id = mt.other_user_id
     LEFT JOIN users u ON u.id = mt.other_user_id
     GROUP BY mt.other_user_id, mt.merchant_id, u.firstname, u.lastname, u.profile_picture, l.last_message_text, l.last_message_at
     ORDER BY l.last_message_at DESC NULLS LAST`,
    [userId]
  );

  return serializeRows(result.rows);
};

const unreadForAdminSql = `
  (
    SELECT COUNT(*)::int
    FROM chat_messages cm
    WHERE cm.thread_id = ct.id
      AND cm.is_deleted = false
      AND cm.is_read = false
      AND cm.sender_id <> ct.merchant_id
  )
`;

const getAdminChats = async () => {
  const result = await db.query(
    `WITH all_threads AS (
       SELECT
         ct.*,
         ${unreadForAdminSql} AS unread_count
       FROM chat_threads ct
       WHERE ct.is_active = true
     ),
     latest AS (
       SELECT DISTINCT ON (customer_id, merchant_id)
         customer_id, merchant_id, last_message_text, last_message_at
       FROM all_threads
       ORDER BY customer_id, merchant_id, last_message_at DESC NULLS LAST
     )
     SELECT
       mt.customer_id AS other_user_id,
       mt.merchant_id,
       u_c.firstname AS other_user_firstname,
       u_c.lastname AS other_user_lastname,
       u_c.profile_picture AS other_user_picture,
       u_m.firstname AS merchant_firstname,
       u_m.lastname AS merchant_lastname,
       COUNT(*)::int AS thread_count,
       COALESCE(SUM(mt.unread_count), 0)::int AS unread_count,
       l.last_message_text,
       l.last_message_at
     FROM all_threads mt
     JOIN latest l ON l.customer_id = mt.customer_id AND l.merchant_id = mt.merchant_id
     LEFT JOIN users u_c ON u_c.id = mt.customer_id
     LEFT JOIN users u_m ON u_m.id = mt.merchant_id
     GROUP BY
       mt.customer_id,
       mt.merchant_id,
       u_c.firstname,
       u_c.lastname,
       u_c.profile_picture,
       u_m.firstname,
       u_m.lastname,
       l.last_message_text,
       l.last_message_at
     ORDER BY l.last_message_at DESC NULLS LAST`
  );

  return serializeRows(result.rows);
};

const getAdminProductThreads = async (customerId, merchantId = null) => {
  const params = [customerId];
  let merchantFilter = "";
  let unreadSql = unreadForAdminSql;

  if (merchantId) {
    params.push(merchantId);
    merchantFilter = " AND ct.merchant_id = $2";
    unreadSql = unreadForUserSql("$2");
  }

  const result = await db.query(
    `SELECT ${THREAD_SELECT}, ${unreadSql} AS unread_count
     ${THREAD_JOINS}
     WHERE ct.is_active = true
       AND ct.customer_id = $1
       ${merchantFilter}
     ORDER BY ct.last_message_at DESC NULLS LAST`,
    params
  );

  return serializeRows(result.rows);
};

const getProductThreadsWithUser = async (userId, otherUserId) => {
  const result = await db.query(
    `SELECT ${THREAD_SELECT}, ${unreadForUserSql("$1")} AS unread_count
     ${THREAD_JOINS}
     WHERE ct.is_active = true
       AND (
         (ct.customer_id = $1 AND ct.merchant_id = $2)
         OR (ct.merchant_id = $1 AND ct.customer_id = $2)
       )
     ORDER BY ct.last_message_at DESC NULLS LAST`,
    [userId, otherUserId]
  );

  return serializeRows(result.rows);
};

const getMessages = async (threadId, limit = 100, offset = 0, after = null) => {
  const params = [threadId];
  let afterClause = "";

  if (after) {
    params.push(after);
    afterClause = ` AND cm.created_at > $${params.length}`;
  }

  params.push(limit, offset);

  const result = await db.query(
    `SELECT
       cm.*,
       cm.thread_id AS room_id,
       ct.product_id,
       u.firstname AS sender_firstname,
       u.lastname AS sender_lastname,
       u.role AS sender_role
     FROM chat_messages cm
     JOIN chat_threads ct ON ct.id = cm.thread_id
     LEFT JOIN users u ON u.id = cm.sender_id
     WHERE cm.thread_id = $1 AND cm.is_deleted = false
     ${afterClause}
     ORDER BY cm.created_at DESC
     LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params
  );

  return serializeRows(result.rows).reverse();
};

const sendMessage = async (
  threadId,
  senderId,
  messageText,
  messageType = "text",
  mediaUrl = null
) => {
  const result = await db.query(
    `INSERT INTO chat_messages (thread_id, room_id, sender_id, message_text, message_type, media_url)
     VALUES ($1, $1, $2, $3, $4, $5)
     RETURNING id`,
    [threadId, senderId, messageText, messageType, mediaUrl]
  );

  const messageId = result.rows[0].id;

  await db.query(
    `UPDATE chat_threads
     SET last_message_text = $2, last_message_at = NOW(), updated_at = NOW()
     WHERE id = $1`,
    [threadId, messageText]
  );

  const fullResult = await db.query(
    `SELECT
       cm.*,
       cm.thread_id AS room_id,
       ct.product_id,
       u.firstname AS sender_firstname,
       u.lastname AS sender_lastname,
       u.role AS sender_role
     FROM chat_messages cm
     JOIN chat_threads ct ON ct.id = cm.thread_id
     LEFT JOIN users u ON u.id = cm.sender_id
     WHERE cm.id = $1`,
    [messageId]
  );

  return serializeRow(fullResult.rows[0]);
};

const markThreadAsRead = async (threadId, userId) => {
  await db.query(
    `UPDATE chat_messages
     SET is_read = true,
         is_delivered = true,
         read_at = COALESCE(read_at, NOW()),
         updated_at = NOW()
     WHERE thread_id = $1
       AND sender_id <> $2
       AND is_read = false
       AND is_deleted = false`,
    [threadId, userId]
  );

  return { success: true };
};

const getTotalUnreadCount = async (userId) => {
  const result = await db.query(
    `SELECT COUNT(*)::int AS total
     FROM chat_messages cm
     JOIN chat_threads ct ON ct.id = cm.thread_id
     WHERE (ct.customer_id = $1 OR ct.merchant_id = $1)
       AND ct.is_active = true
       AND cm.is_deleted = false
       AND cm.is_read = false
       AND cm.sender_id <> $1`,
    [userId]
  );

  return result.rows[0]?.total || 0;
};

const getChatStats = async () => {
  const countsResult = await db.query(
    `SELECT
       (SELECT COUNT(*)::int FROM chat_threads WHERE is_active = true) AS total_threads,
       (SELECT COUNT(*)::int FROM chat_messages WHERE is_deleted = false) AS total_messages,
       (SELECT COUNT(DISTINCT customer_id)::int FROM chat_threads WHERE is_active = true) AS active_customers,
       (SELECT COUNT(DISTINCT merchant_id)::int FROM chat_threads WHERE is_active = true) AS active_merchants`
  );

  const monthlyResult = await db.query(
    `SELECT
       EXTRACT(MONTH FROM created_at)::int AS month_num,
       COUNT(*)::int AS count
     FROM chat_messages
     WHERE is_deleted = false
       AND created_at >= NOW() - INTERVAL '12 months'
     GROUP BY EXTRACT(MONTH FROM created_at)
     ORDER BY month_num`
  );

  return {
    ...countsResult.rows[0],
    monthlyMessages: monthlyResult.rows,
  };
};

module.exports = {
  findOrCreateThread,
  getThreadById,
  getMyChats,
  getAdminChats,
  getAdminProductThreads,
  getProductThreadsWithUser,
  getMessages,
  sendMessage,
  markThreadAsRead,
  getTotalUnreadCount,
  getChatStats,
};
