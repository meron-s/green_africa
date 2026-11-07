-- ============================================
-- COMPLETE CHAT SYSTEM DATABASE SCHEMA
-- ============================================
-- This migration creates all tables needed for the chat system

-- Drop existing tables if they exist (for clean migration)
DROP TABLE IF EXISTS message_read_status CASCADE;
DROP TABLE IF EXISTS unread_counts CASCADE;
DROP TABLE IF EXISTS chat_messages CASCADE;
DROP TABLE IF EXISTS chat_room_products CASCADE;
DROP TABLE IF EXISTS chat_rooms CASCADE;

-- ============================================
-- 1. CHAT ROOMS TABLE
-- ============================================
-- Represents a conversation between a customer and a merchant
CREATE TABLE chat_rooms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  merchant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  is_blocked BOOLEAN NOT NULL DEFAULT FALSE,
  blocked_by UUID REFERENCES users(id) ON DELETE SET NULL,
  blocked_at TIMESTAMPTZ,
  last_message_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  
  -- Ensure one room per customer-merchant pair
  UNIQUE(customer_id, merchant_id)
);

-- ============================================
-- 2. CHAT ROOM PRODUCTS TABLE
-- ============================================
-- Tracks which products are discussed in a chat room
-- One room can have multiple products
CREATE TABLE chat_room_products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  added_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  
  -- Prevent duplicate products in same room
  UNIQUE(room_id, product_id)
);

-- ============================================
-- 3. CHAT MESSAGES TABLE
-- ============================================
-- Stores individual messages in chat rooms
CREATE TABLE chat_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID REFERENCES chat_rooms(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  message_text TEXT NOT NULL,
  message_type TEXT NOT NULL DEFAULT 'text', -- 'text', 'image', 'file'
  media_url TEXT,
  is_edited BOOLEAN NOT NULL DEFAULT FALSE,
  edited_at TIMESTAMPTZ,
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================
-- 4. MESSAGE READ STATUS TABLE
-- ============================================
-- Tracks delivery and read status for each message per user
CREATE TABLE message_read_status (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id UUID NOT NULL REFERENCES chat_messages(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  is_delivered BOOLEAN NOT NULL DEFAULT FALSE,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  delivered_at TIMESTAMPTZ,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  
  -- One read status per user per message
  UNIQUE(message_id, user_id)
);

-- ============================================
-- 5. UNREAD COUNTS TABLE
-- ============================================
-- Maintains unread message counts for efficient badge display
-- Separate counts per room and optionally per product
CREATE TABLE unread_counts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id UUID NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  unread_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  
  -- Unique counter per room-user-product combination
  UNIQUE(room_id, user_id, product_id)
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================

-- Chat Rooms indexes
CREATE INDEX idx_chat_rooms_customer ON chat_rooms(customer_id) WHERE is_active = true;
CREATE INDEX idx_chat_rooms_merchant ON chat_rooms(merchant_id) WHERE is_active = true;
CREATE INDEX idx_chat_rooms_last_message ON chat_rooms(last_message_at DESC) WHERE is_active = true;

-- Chat Room Products indexes
CREATE INDEX idx_chat_room_products_room ON chat_room_products(room_id) WHERE is_active = true;
CREATE INDEX idx_chat_room_products_product ON chat_room_products(product_id) WHERE is_active = true;

-- Chat Messages indexes
CREATE INDEX idx_chat_messages_room ON chat_messages(room_id, created_at DESC) WHERE is_deleted = false;
CREATE INDEX idx_chat_messages_sender ON chat_messages(sender_id);
CREATE INDEX idx_chat_messages_product ON chat_messages(product_id) WHERE product_id IS NOT NULL;
CREATE INDEX idx_chat_messages_created ON chat_messages(created_at DESC);
CREATE INDEX idx_chat_messages_text_search ON chat_messages USING gin(to_tsvector('english', message_text));

-- Message Read Status indexes
CREATE INDEX idx_message_read_status_message ON message_read_status(message_id);
CREATE INDEX idx_message_read_status_user ON message_read_status(user_id);
CREATE INDEX idx_message_read_status_unread ON message_read_status(user_id, is_read) WHERE is_read = false;

-- Unread Counts indexes
CREATE INDEX idx_unread_counts_user ON unread_counts(user_id);
CREATE INDEX idx_unread_counts_room ON unread_counts(room_id, user_id);

-- ============================================
-- TRIGGERS FOR AUTOMATIC UPDATES
-- ============================================

-- Update room's last_message_at when a new message is sent
CREATE OR REPLACE FUNCTION update_room_last_message()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.room_id IS NOT NULL THEN
    UPDATE chat_rooms
    SET last_message_at = NEW.created_at,
        updated_at = NOW()
    WHERE id = NEW.room_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_room_last_message
AFTER INSERT ON chat_messages
FOR EACH ROW
EXECUTE FUNCTION update_room_last_message();

-- Increment unread count when new message is sent
CREATE OR REPLACE FUNCTION increment_unread_count()
RETURNS TRIGGER AS $$
DECLARE
  recipient_id UUID;
BEGIN
  IF NEW.room_id IS NULL THEN
    RETURN NEW;
  END IF;

  -- Determine recipient (the other person in the room)
  SELECT CASE 
    WHEN customer_id = NEW.sender_id THEN merchant_id 
    ELSE customer_id 
  END INTO recipient_id
  FROM chat_rooms
  WHERE id = NEW.room_id;
  
  IF recipient_id IS NOT NULL THEN
    -- Increment room-level unread count
    INSERT INTO unread_counts (room_id, user_id, product_id, unread_count)
    VALUES (NEW.room_id, recipient_id, NULL, 1)
    ON CONFLICT (room_id, user_id, product_id)
    DO UPDATE SET unread_count = unread_counts.unread_count + 1, updated_at = NOW();
    
    -- If message is about a specific product, increment product-level count
    IF NEW.product_id IS NOT NULL THEN
      INSERT INTO unread_counts (room_id, user_id, product_id, unread_count)
      VALUES (NEW.room_id, recipient_id, NEW.product_id, 1)
      ON CONFLICT (room_id, user_id, product_id)
      DO UPDATE SET unread_count = unread_counts.unread_count + 1, updated_at = NOW();
    END IF;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_increment_unread_count
AFTER INSERT ON chat_messages
FOR EACH ROW
EXECUTE FUNCTION increment_unread_count();

-- Auto-create message read status for recipient
CREATE OR REPLACE FUNCTION create_message_read_status()
RETURNS TRIGGER AS $$
DECLARE
  recipient_id UUID;
BEGIN
  IF NEW.room_id IS NULL THEN
    RETURN NEW;
  END IF;

  -- Determine recipient
  SELECT CASE 
    WHEN customer_id = NEW.sender_id THEN merchant_id 
    ELSE customer_id 
  END INTO recipient_id
  FROM chat_rooms
  WHERE id = NEW.room_id;
  
  IF recipient_id IS NOT NULL THEN
    -- Create read status entry for recipient
    INSERT INTO message_read_status (message_id, user_id, is_delivered, is_read)
    VALUES (NEW.id, recipient_id, FALSE, FALSE);
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_create_message_read_status
AFTER INSERT ON chat_messages
FOR EACH ROW
EXECUTE FUNCTION create_message_read_status();

-- ============================================
-- INITIAL DATA / CLEANUP
-- ============================================

-- Clean up any orphaned records
DELETE FROM messages WHERE chat NOT IN (SELECT id FROM chats);

COMMENT ON TABLE chat_rooms IS 'One-to-one chat rooms between customers and merchants';
COMMENT ON TABLE chat_room_products IS 'Products discussed in each chat room (many-to-many)';
COMMENT ON TABLE chat_messages IS 'Individual messages in chat rooms';
COMMENT ON TABLE message_read_status IS 'Read receipts and delivery status for messages';
COMMENT ON TABLE unread_counts IS 'Cached unread message counts for badge display';
