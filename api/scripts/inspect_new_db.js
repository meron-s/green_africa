const path = require("path");
require("dotenv").config({ path: path.join(__dirname, "..", ".env") });
const { Pool } = require('pg');

const newUrl = process.env.Postgres_URL || process.env.DATABASE_URL;

async function checkNew() {
  if (!newUrl) {
    console.error("Error: Postgres_URL or DATABASE_URL must be configured in .env");
    process.exit(1);
  }
  const pool = new Pool({ connectionString: newUrl, ssl: { rejectUnauthorized: false } });
  const res = await pool.query(`
    SELECT table_name 
    FROM information_schema.tables 
    WHERE table_schema = 'public' AND table_type = 'BASE TABLE' 
    ORDER BY table_name;
  `);
  console.log('New DB tables count:', res.rows.length);
  console.log('Tables in New DB:', res.rows.map(r => r.table_name));
  
  if (res.rows.length > 0) {
    for (const r of res.rows) {
      const c = await pool.query(`SELECT COUNT(*) FROM "${r.table_name}"`);
      console.log(`- ${r.table_name}: ${c.rows[0].count} rows`);
    }
  }
  await pool.end();
}

checkNew().catch(console.error);
