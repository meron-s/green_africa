const { Pool } = require("pg");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || process.env.Postgres_URL,
  ssl: process.env.NODE_ENV === "production" ? { rejectUnauthorized: false } : false,
});

async function applyMigration() {
  const client = await pool.connect();
  
  try {
    console.log("🔧 Starting chat system migration...");
    console.log("");
    
    // Read the migration SQL
    const sql = fs.readFileSync(
      path.join(__dirname, "migrations", "create_chat_system.sql"),
      "utf8"
    );
    
    // Execute migration
    await client.query(sql);
    
    console.log("✅ Chat system migration complete!");
    console.log("");
    console.log("📊 Created tables:");
    console.log("   ✓ chat_rooms - Customer-Merchant chat rooms");
    console.log("   ✓ chat_room_products - Products in each room");
    console.log("   ✓ chat_messages - All chat messages");
    console.log("   ✓ message_read_status - Read receipts (Telegram-style)");
    console.log("   ✓ unread_counts - Cached unread counts");
    console.log("");
    console.log("🔥 Removed tables:");
    console.log("   ✗ cart - Traditional cart system");
    console.log("   ✗ cart_items - Cart items");
    console.log("   ✗ orders - Traditional orders");
    console.log("   ✗ order_items - Order items");
    console.log("   ✗ payments - Payment records");
    console.log("   ✗ transactions - Transaction logs");
    console.log("");
    console.log("🎯 New Features Available:");
    console.log("   • Real-time chat with merchants");
    console.log("   • Product-contexted conversations");
    console.log("   • Telegram-style read receipts");
    console.log("   • Unread message badges");
    console.log("   • Typing indicators");
    console.log("   • Admin chat monitoring");
    console.log("");
    console.log("🚀 Next steps:");
    console.log("   1. Restart your API server: npm run dev");
    console.log("   2. Test chat endpoints");
    console.log("   3. Implement frontend UI");
    console.log("");
    console.log("📚 See CHAT_TRANSFORMATION_GUIDE.md for details");
    
  } catch (error) {
    console.error("");
    console.error("❌ Migration failed!");
    console.error("");
    console.error("Error:", error.message);
    console.error("");
    console.error("💡 Troubleshooting:");
    console.error("   • Ensure PostgreSQL is running");
    console.error("   • Check DATABASE_URL in .env");
    console.error("   • Verify database connection");
    console.error("   • Check if tables already exist");
    console.error("");
    throw error;
  } finally {
    client.release();
    await pool.end();
  }
}

// Run migration
if (require.main === module) {
  applyMigration()
    .then(() => {
      console.log("🎉 Transformation to chat-based commerce complete!");
      process.exit(0);
    })
    .catch(() => {
      console.error("💥 Migration aborted.");
      process.exit(1);
    });
}

module.exports = { applyMigration };
