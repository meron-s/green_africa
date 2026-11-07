/**
 * Restores product_categories.image from activity log payloads when DB image is null.
 * Run on server: node scripts/backfill_category_images_from_activities.js
 */
const db = require("../configure/wubFashionDB");
const { extractImageUrl } = require("../utils/imageUrl");

const pickImageFromDetails = (details) => {
  if (!details) return null;
  if (typeof details === "string") {
    try {
      details = JSON.parse(details);
    } catch {
      return null;
    }
  }
  if (typeof details !== "object") return null;

  const buckets = [
    details.createdCategory,
    details.updatedCategory,
    details.deletedCategory,
    details.deletedCoupon,
  ];

  for (const bucket of buckets) {
    const url = extractImageUrl(bucket?.image ?? bucket?.Image ?? bucket?.imageUrl);
    if (url) return url;
  }

  return null;
};

async function main() {
  const activities = await db.query(
    `SELECT resource_id, action, details, timestamp
     FROM activity_logs
     WHERE resource = 'Category'
       AND action IN ('Create Category', 'Update Category')
     ORDER BY timestamp DESC`
  );

  const imageByCategoryId = new Map();

  for (const row of activities.rows) {
    const categoryId = row.resource_id;
    if (!categoryId || imageByCategoryId.has(categoryId)) continue;

    const url = pickImageFromDetails(row.details);
    if (url) {
      imageByCategoryId.set(String(categoryId), url);
    }
  }

  const categories = await db.query(
    `SELECT id, title, image FROM product_categories WHERE image IS NULL OR TRIM(image) = ''`
  );

  let updated = 0;
  for (const cat of categories.rows) {
    const url = imageByCategoryId.get(String(cat.id));
    if (!url) continue;

    await db.query(
      `UPDATE product_categories SET image = $1, updated_at = NOW() WHERE id = $2`,
      [url, cat.id]
    );
    updated += 1;
    console.log(`Restored "${cat.title}" -> ${url}`);
  }

  console.log(`Done. Restored ${updated} category image(s).`);
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
