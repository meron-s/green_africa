-- Run once on production PostgreSQL if category images are not saving.
ALTER TABLE product_categories ADD COLUMN IF NOT EXISTS image TEXT;
