-- Centralized Marketplace Migration
-- 1. Add whatsapp and telegram contact columns to users
ALTER TABLE users ADD COLUMN IF NOT EXISTS whatsapp TEXT DEFAULT '';
ALTER TABLE users ADD COLUMN IF NOT EXISTS telegram TEXT DEFAULT '';

-- 2. Ensure store column in products can be NULL for central marketplace
ALTER TABLE products ALTER COLUMN store DROP NOT NULL;

-- 3. Migrate any existing merchant roles to user (customer) role to prevent merchant self-service access
-- All customer records, orders, and products are preserved.
UPDATE users SET role = 'user' WHERE LOWER(role) = 'merchant';

-- 4. Ensure activity_logs index exists for efficient audit trail
CREATE INDEX IF NOT EXISTS idx_activity_logs_action ON activity_logs(action);
CREATE INDEX IF NOT EXISTS idx_users_role_status ON users(role, is_active);
