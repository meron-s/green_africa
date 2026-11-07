const db = require('../configure/wubFashionDB');

async function main() {
  try {
    const res = await db.query('SELECT id, title, image, created_at FROM product_categories ORDER BY created_at DESC');
    console.log('Categories:');
    console.log(JSON.stringify(res.rows, null, 2));
  } catch (e) {
    console.error(e);
  } finally {
    process.exit();
  }
}

main();
