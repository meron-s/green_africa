-- Migration: 003_product_search_indexes.sql
-- Optimizes product catalog search and filtering

CREATE INDEX IF NOT EXISTS idx_products_approved ON products(product_approved);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_subcategory ON products(subcategory);
CREATE INDEX IF NOT EXISTS idx_products_price ON products(price);
CREATE INDEX IF NOT EXISTS idx_products_created_at ON products(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_products_attributes_gin ON products USING gin(attributes);
