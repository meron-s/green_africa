-- Ensure whatsapp and telegram columns exist on users
ALTER TABLE users ADD COLUMN IF NOT EXISTS whatsapp TEXT DEFAULT '';
ALTER TABLE users ADD COLUMN IF NOT EXISTS telegram TEXT DEFAULT '';

-- Update System Admin contact details to 0961647532
UPDATE users 
SET mobile = '0961647532',
    whatsapp = '0961647532',
    telegram = '0961647532',
    firstname = 'System',
    lastname = 'Admin'
WHERE LOWER(firstname) = 'system' AND role = 'admin';

-- Assign existing approved products to System Admin
UPDATE products
SET postedbyuserid = (
  SELECT id FROM users 
  WHERE LOWER(firstname) = 'system' AND role = 'admin' 
  ORDER BY created_at ASC 
  LIMIT 1
)
WHERE product_approved = 'approved' OR product_approved IS NULL;

