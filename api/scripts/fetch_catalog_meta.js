const path = require("path");
require("dotenv").config({ path: path.join(__dirname, "..", ".env") });
const db = require("../configure/wubFashionDB");

async function check() {
  try {
    const cats = await db.query("SELECT id, title FROM product_categories ORDER BY id");
    const subs = await db.query("SELECT id, title, category FROM product_subcategories ORDER BY category, id");
    console.log(`=== CATEGORIES (${cats.rows.length}) ===`);
    console.log(cats.rows.map(c => c.title));
    
    console.log(`\n=== SUBCATEGORIES (${subs.rows.length}) ===`);
    const subMap = {};
    subs.rows.forEach(s => {
      if (!subMap[s.category]) subMap[s.category] = [];
      subMap[s.category].push(s.title);
    });
    console.log(JSON.stringify(subMap, null, 2));

    const userCols = await db.query("SELECT column_name, data_type, is_nullable FROM information_schema.columns WHERE table_name = 'users'");
    console.log("\n=== USERS COLUMNS ===");
    console.log(userCols.rows.map(c => `${c.column_name} (${c.data_type})`).join(", "));

    const storeCols = await db.query("SELECT column_name, data_type, is_nullable FROM information_schema.columns WHERE table_name = 'stores'");
    console.log("\n=== STORES COLUMNS ===");
    console.log(storeCols.rows.map(c => `${c.column_name} (${c.data_type})`).join(", "));

    const prodCols = await db.query("SELECT column_name, data_type, is_nullable FROM information_schema.columns WHERE table_name = 'products'");
    console.log("\n=== PRODUCTS COLUMNS ===");
    console.log(prodCols.rows.map(c => `${c.column_name} (${c.data_type})`).join(", "));

    const existingUsers = await db.query("SELECT id, email, role, firstname, lastname FROM users LIMIT 10");
    console.log("\n=== EXISTING USERS ===");
    console.table(existingUsers.rows);

    const existingStores = await db.query("SELECT id, store_name, owner_id FROM stores LIMIT 10");
    console.log("\n=== EXISTING STORES ===");
    console.table(existingStores.rows);

  } catch (err) {
    console.error("Error executing query:", err);
  } finally {
    process.exit();
  }
}
check();

