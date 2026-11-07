/**
 * Apply Chat System Migration
 * Run this to create all chat-related tables
 */

const db = require("../configure/wubFashionDB");
const fs = require("fs");
const path = require("path");

async function applyMigration() {
  try {
    console.log("🚀 Starting chat system migration...");

    // Read the migration SQL file
    const migrationPath = path.join(__dirname, "migrations", "002_chat_system.sql");
    const migrationSQL = fs.readFileSync(migrationPath, "utf8");

    // Execute the migration
    await db.query(migrationSQL);

    console.log("✅ Chat system migration completed successfully!");
    console.log("\nCreated tables:");
    console.log("  - chat_rooms");
    console.log("  - chat_room_products");
    console.log("  - chat_messages");
    console.log("  - message_read_status");
    console.log("  - unread_counts");
    console.log("\nCreated indexes and triggers for performance");

    process.exit(0);
  } catch (error) {
    console.error("❌ Migration failed:", error.message);
    console.error(error);
    process.exit(1);
  }
}

// Run migration
applyMigration();
