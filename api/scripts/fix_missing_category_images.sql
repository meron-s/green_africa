-- Run in cPanel → phpPgAdmin (or psql) on production DB.
-- Restores images from known Cloudinary URLs logged when categories were created.

UPDATE product_categories
SET image = 'https://res.cloudinary.com/udiar6as/image/upload/v1793125551/cgui3rrqj9olc5hcbmrw.jpg',
    updated_at = NOW()
WHERE id = 'fee24f7b-213f-4f81-abe6-3e068c270b88'; -- food3

UPDATE product_categories
SET image = 'https://res.cloudinary.com/udiar6as/image/upload/v1793122510/jmxoj8yp23zmpoch5rvc.jpg',
    updated_at = NOW()
WHERE id = 'e989b5e0-08f5-449e-bd47-b9f97498610f'; -- food 2

-- Optional: remove test category or set its image
-- DELETE FROM product_categories WHERE id = '0c5ac018-3d30-4d1c-9365-8dc572761d71';
