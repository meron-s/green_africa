/**
 * Normalizes product_categories.image values in the database (JSON blobs -> HTTPS URL).
 * Run on the server: node scripts/fix_category_images.js
 */
const db = require("../configure/wubFashionDB");
const { extractImageUrl } = require("../utils/imageUrl");

async function main() {
  const res = await db.query("SELECT id, title, image FROM product_categories");
  let updated = 0;

  for (const row of res.rows) {
    const normalized = extractImageUrl(row.image);
    const current = row.image ? String(row.image).trim() : null;

    if (normalized === current) {
      continue;
    }

    await db.query("UPDATE product_categories SET image = $1, updated_at = NOW() WHERE id = $2", [
      normalized,
      row.id,
    ]);
    updated += 1;
    console.log(`Updated "${row.title}": ${current || "(null)"} -> ${normalized || "(null)"}`);
  }

  console.log(`Done. ${updated} row(s) updated.`);
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
