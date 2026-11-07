const db = require('../configure/wubFashionDB');

async function runMigration() {
  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    console.log('1. Creating chat_threads table...');
    await client.query(`
      CREATE TABLE IF NOT EXISTS chat_threads (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        customer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        merchant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
        last_message_text TEXT,
        last_message_at TIMESTAMPTZ,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        is_blocked BOOLEAN NOT NULL DEFAULT FALSE,
        blocked_by UUID REFERENCES users(id) ON DELETE SET NULL,
        blocked_at TIMESTAMPTZ,
        created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
        UNIQUE (customer_id, merchant_id, product_id)
      );
    `);

    console.log('2. Adding columns to chat_messages...');
    await client.query(`
      ALTER TABLE chat_messages ADD COLUMN IF NOT EXISTS thread_id UUID REFERENCES chat_threads(id) ON DELETE CASCADE;
      ALTER TABLE chat_messages ADD COLUMN IF NOT EXISTS is_read BOOLEAN NOT NULL DEFAULT FALSE;
      ALTER TABLE chat_messages ADD COLUMN IF NOT EXISTS is_delivered BOOLEAN NOT NULL DEFAULT FALSE;
      ALTER TABLE chat_messages ADD COLUMN IF NOT EXISTS read_at TIMESTAMPTZ;
    `);

    console.log('3. Creating performance indexes...');
    await client.query(`
      CREATE INDEX IF NOT EXISTS idx_chat_threads_customer ON chat_threads(customer_id) WHERE is_active = true;
      CREATE INDEX IF NOT EXISTS idx_chat_threads_merchant ON chat_threads(merchant_id) WHERE is_active = true;
      CREATE INDEX IF NOT EXISTS idx_chat_threads_product ON chat_threads(product_id);
      CREATE INDEX IF NOT EXISTS idx_chat_threads_last_msg ON chat_threads(last_message_at DESC NULLS LAST);
      CREATE INDEX IF NOT EXISTS idx_chat_messages_thread ON chat_messages(thread_id, created_at DESC) WHERE is_deleted = false;
      CREATE INDEX IF NOT EXISTS idx_chat_messages_unread ON chat_messages(thread_id, is_read, sender_id) WHERE is_deleted = false AND is_read = false;
    `);

    await client.query('COMMIT');
    console.log('✅ Migration applied successfully!');

    // Test calling the repository methods!
    const chatRepo = require('../repositories/chatThreadRepository');
    const userRes = await client.query('SELECT id, role FROM users LIMIT 3');
    for (const u of userRes.rows) {
      const count = await chatRepo.getTotalUnreadCount(u.id);
      const chats = await chatRepo.getMyChats(u.id, u.role === 'merchant' ? 'merchant' : 'customer');
      console.log(`User ${u.id} (${u.role}): unread=${count}, chats=${chats.length}`);
    }

  } catch (err) {
    await client.query('ROLLBACK');
    console.error('❌ Migration failed:', err);
  } finally {
    client.release();
    process.exit();
  }
}

runMigration();
