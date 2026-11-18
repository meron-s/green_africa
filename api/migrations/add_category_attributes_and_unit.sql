-- Migration: Add attributes JSONB and unit column to products
ALTER TABLE products ADD COLUMN IF NOT EXISTS unit TEXT DEFAULT NULL;
ALTER TABLE products ADD COLUMN IF NOT EXISTS attributes JSONB NOT NULL DEFAULT '{}'::jsonb;
