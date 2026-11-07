-- ============================================
-- CHAT-BASED COMMERCE TRANSFORMATION
-- ============================================
-- This migration transforms the e-commerce platform from 
-- cart/order system to chat-based commerce system
-- ============================================

-- ============================================
-- STEP 1: REMOVE OLD CART/ORDER SYSTEM
-- ============================================

-- Drop cart-related tables
DROP TABLE IF EXISTS cart CASCADE;
DROP TABLE IF EXISTS cart_items CASCADE;

-- Drop order-related tables
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;

-- Drop payment-related tables (if separate)
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;

-- Remove sold tracking from products (optional - keep quantity for inventory only)
-- ALTER TABLE products DROP COLUMN IF EXISTS sold;

-- ============================================
-- STEP 2: CREATE CHAT SYSTEM TABLES
-- ============================================

-- Chat Rooms (One room per Customer-Merchant pair)
CREATE TABLE chat_rooms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  merchant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Metadata
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  last_message_at TIMESTAMP,
  
  -- Status
  is_active BOOLEAN DEFAULT true,
  is_blocked BOOLEAN DEFAULT false,
  blocked_by UUID REFERENCES users(id),
  blocked_at TIMESTAMP,
  
  -- Ensure one room per customer-merchant pair
  UNIQUE(customer_id, merchant_id)
);

-- Chat Room Products (Products discussed in each room)
CREATE TABLE chat_room_products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  
  -- Metadata
  added_at TIMESTAMP DEFAULT NOW(),
  added_by UUID REFERENCES users(id),
  
  -- Status
  is_active BOOLEAN DEFAULT true,
  
  -- Prevent duplicate products in same room
  UNIQUE(room_id, product_id)
);

-- Messages
CREATE TABLE chat_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL, -- Message context
  sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Message content
  message_text TEXT,
  message_type VARCHAR(50) DEFAULT 'text', -- text, image, file, product_link, system
  media_url TEXT, -- For images/files
  
  -- Metadata
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  edited_at TIMESTAMP,
  
  -- Status
  is_deleted BOOLEAN DEFAULT false,
  is_system_message BOOLEAN DEFAULT false
);

-- Message Read Status (Who has read each message)
CREATE TABLE message_read_status (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id UUID NOT NULL REFERENCES chat_messages(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Status tracking
  is_delivered BOOLEAN DEFAULT false,
  is_read BOOLEAN DEFAULT false,
  
  -- Timestamps
  delivered_at TIMESTAMP,
  read_at TIMESTAMP,
  
  -- One status record per user per message
  UNIQUE(message_id, user_id)
);

-- Unread Count Cache (For performance - quick unread badge display)
CREATE TABLE unread_counts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE CASCADE, -- NULL = room level
  
  -- Count
  unread_count INTEGER DEFAULT 0,
  last_message_id UUID REFERENCES chat_messages(id),
  
  -- Timestamp
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- One count per user per room (per product if specified)
  UNIQUE(room_id, user_id, product_id)
);

-- ============================================
-- STEP 3: CREATE INDEXES FOR PERFORMANCE
-- ============================================

-- Chat Rooms indexes
CREATE INDEX idx_chat_rooms_customer ON chat_rooms(customer_id);
CREATE INDEX idx_chat_rooms_merchant ON chat_rooms(merchant_id);
CREATE INDEX idx_chat_rooms_last_message ON chat_rooms(last_message_at DESC);
CREATE INDEX idx_chat_rooms_active ON chat_rooms(is_active);

-- Chat Room Products indexes
CREATE INDEX idx_chat_room_products_room ON chat_room_products(room_id);
CREATE INDEX idx_chat_room_products_product ON chat_room_products(product_id);

-- Messages indexes
CREATE INDEX idx_chat_messages_room ON chat_messages(room_id);
CREATE INDEX idx_chat_messages_sender ON chat_messages(sender_id);
CREATE INDEX idx_chat_messages_product ON chat_messages(product_id);
CREATE INDEX idx_chat_messages_created ON chat_messages(created_at DESC);
CREATE INDEX idx_chat_messages_room_created ON chat_messages(room_id, created_at DESC);

-- Message Read Status indexes
CREATE INDEX idx_message_read_status_message ON message_read_status(message_id);
CREATE INDEX idx_message_read_status_user ON message_read_status(user_id);
CREATE INDEX idx_message_read_status_unread ON message_read_status(user_id, is_read);

-- Unread Counts indexes
CREATE INDEX idx_unread_counts_room ON unread_counts(room_id);
CREATE INDEX idx_unread_counts_user ON unread_counts(user_id);
CREATE INDEX idx_unread_counts_user_room ON unread_counts(user_id, room_id);

-- ============================================
-- STEP 4: CREATE TRIGGERS
-- ============================================

-- Update room's last_message_at when new message is sent
CREATE OR REPLACE FUNCTION update_room_last_message()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE chat_rooms
  SET 
    last_message_at = NEW.created_at,
    updated_at = NOW()
  WHERE id = NEW.room_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_room_last_message
AFTER INSERT ON chat_messages
FOR EACH ROW
EXECUTE FUNCTION update_room_last_message();

-- Increment unread count when message is sent
CREATE OR REPLACE FUNCTION increment_unread_count()
RETURNS TRIGGER AS $$
BEGIN
  -- Increment for the recipient (not sender)
  INSERT INTO unread_counts (room_id, user_id, product_id, unread_count, last_message_id, updated_at)
  SELECT 
    NEW.room_id,
    CASE 
      WHEN cr.customer_id = NEW.sender_id THEN cr.merchant_id
      ELSE cr.customer_id
    END as user_id,
    NEW.product_id,
    1,
    NEW.id,
    NOW()
  FROM chat_rooms cr
  WHERE cr.id = NEW.room_id
  ON CONFLICT (room_id, user_id, product_id)
  DO UPDATE SET
    unread_count = unread_counts.unread_count + 1,
    last_message_id = NEW.id,
    updated_at = NOW();
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_increment_unread_count
AFTER INSERT ON chat_messages
FOR EACH ROW
WHEN (NEW.is_system_message = false AND NEW.is_deleted = false)
EXECUTE FUNCTION increment_unread_count();

-- Reset unread count when messages are read
CREATE OR REPLACE FUNCTION reset_unread_count()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.is_read = true AND OLD.is_read = false THEN
    UPDATE unread_counts uc
    SET 
      unread_count = GREATEST(0, unread_count - 1),
      updated_at = NOW()
    FROM chat_messages cm
    WHERE 
      cm.id = NEW.message_id
      AND uc.room_id = cm.room_id
      AND uc.user_id = NEW.user_id
      AND (uc.product_id = cm.product_id OR (uc.product_id IS NULL AND cm.product_id IS NULL));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_reset_unread_count
AFTER UPDATE ON message_read_status
FOR EACH ROW
EXECUTE FUNCTION reset_unread_count();

-- ============================================
-- STEP 5: INSERT SAMPLE DATA (Optional)
-- ============================================

-- System message for migration
INSERT INTO chat_messages (room_id, sender_id, message_text, message_type, is_system_message)
SELECT 
  cr.id,
  cr.merchant_id,
  'Chat system enabled! Start discussing products here.',
  'system',
  true
FROM chat_rooms cr
WHERE NOT EXISTS (
  SELECT 1 FROM chat_messages WHERE room_id = cr.id
);

-- ============================================
-- MIGRATION COMPLETE
-- ============================================

COMMENT ON TABLE chat_rooms IS 'Chat rooms between customers and merchants';
COMMENT ON TABLE chat_room_products IS 'Products being discussed in each chat room';
COMMENT ON TABLE chat_messages IS 'All chat messages with product context';
COMMENT ON TABLE message_read_status IS 'Message delivery and read receipts (Telegram-style)';
COMMENT ON TABLE unread_counts IS 'Cached unread message counts for performance';
