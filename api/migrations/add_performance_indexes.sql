-- Performance Optimization: Add Indexes to improve query speed

-- Users table indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);

-- Products table indexes
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_subcategory ON products(subcategory);
CREATE INDEX IF NOT EXISTS idx_products_store ON products(store);
CREATE INDEX IF NOT EXISTS idx_products_postedbyuserid ON products(postedbyuserid);
CREATE INDEX IF NOT EXISTS idx_products_product_approved ON products(product_approved);
CREATE INDEX IF NOT EXISTS idx_products_created_at ON products(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_products_updated_at ON products(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_products_price ON products(price);
CREATE INDEX IF NOT EXISTS idx_products_quantity ON products(quantity);

-- Composite index for common queries
CREATE INDEX IF NOT EXISTS idx_products_approved_created ON products(product_approved, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_products_store_approved ON products(store, product_approved);

-- Orders table indexes
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_status ON orders(order_status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_paid_at ON orders(paid_at);

-- Composite index for order queries
CREATE INDEX IF NOT EXISTS idx_orders_user_created ON orders(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_status_created ON orders(order_status, created_at DESC);

-- Cart table indexes (if exists)
DO $$
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'carts') THEN
        CREATE INDEX IF NOT EXISTS idx_cart_user_id ON carts(user_id);
        CREATE INDEX IF NOT EXISTS idx_cart_product_id ON carts(product_id);
    END IF;
END $$;

-- Wishlist indexes (if exists)
DO $$
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'wishlists') THEN
        CREATE INDEX IF NOT EXISTS idx_wishlist_user_id ON wishlists(user_id);
        CREATE INDEX IF NOT EXISTS idx_wishlist_product_id ON wishlists(product_id);
    END IF;
END $$;

-- Stores table indexes (if exists)
DO $$
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'stores') THEN
        CREATE INDEX IF NOT EXISTS idx_stores_owner_id ON stores(owner_id);
    END IF;
END $$;

-- Analyze tables to update statistics for query planner
ANALYZE users;
ANALYZE products;
ANALYZE orders;
