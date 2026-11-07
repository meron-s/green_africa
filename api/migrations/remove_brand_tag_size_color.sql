-- Migration: Remove brand, tag, size, and color from database schema

-- 1. Add images column to products if not exists
ALTER TABLE products ADD COLUMN IF NOT EXISTS images JSONB NOT NULL DEFAULT '[]'::jsonb;

-- 2. Drop obsolete columns from products if they exist
ALTER TABLE products DROP COLUMN IF EXISTS brand;
ALTER TABLE products DROP COLUMN IF EXISTS colors;
ALTER TABLE products DROP COLUMN IF EXISTS tags;

-- 3. Drop obsolete columns from carts if they exist
ALTER TABLE carts DROP COLUMN IF EXISTS selected_color;
ALTER TABLE carts DROP COLUMN IF EXISTS selected_size;
ALTER TABLE carts DROP COLUMN IF EXISTS color;

-- 4. Drop obsolete tables if they exist
DROP TABLE IF EXISTS brands CASCADE;
DROP TABLE IF EXISTS colors CASCADE;
DROP TABLE IF EXISTS tags CASCADE;
DROP TABLE IF EXISTS sizes CASCADE;
