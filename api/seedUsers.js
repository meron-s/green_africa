const path = require("path");
require("dotenv").config({ path: path.join(__dirname, ".env") });
const connectDB = require("./configure/wubFashionDB");
const db = require("./configure/wubFashionDB");
const userRepository = require("./repositories/userRepository");
const storeRepository = require("./repositories/storeRepository");
const { hashPassword } = require("./services/passwordService");
const { v4: uuidv4 } = require("uuid");

const targetUsers = [
  {
    email: "superadmin@gmail.com",
    password: "12345678",
    role: "superAdmin",
    firstname: "Super",
    lastname: "Admin",
    mobile: "+251911111111",
  },
  {
    email: "admin@gmail.com",
    password: "12345678",
    role: "admin",
    firstname: "System",
    lastname: "Admin",
    mobile: "+251922222222",
  },
  {
    email: "merchant@gmail.com",
    password: "12345678",
    role: "merchant",
    firstname: "Merchant",
    lastname: "User",
    mobile: "+251933333333",
    storeName: "Merchant Store",
  },
  {
    email: "customer@gmail.com",
    password: "12345678",
    role: "user",
    firstname: "Customer",
    lastname: "User",
    mobile: "+251944444444",
  }
];

async function seed() {
  console.log("Connecting to DB...");
  await connectDB();

  // Purge any deliveryBoy accounts from DB
  await db.query(`DELETE FROM users WHERE role = 'deliveryBoy' OR email = 'delivery@gmail.com'`);
  await db.query(`DROP TABLE IF EXISTS delivery_assignments CASCADE`);

  for (const config of targetUsers) {
    const normalizedEmail = config.email.toLowerCase().trim();
    const hashedPassword = await hashPassword(config.password);

    // Check if user with this email exists
    const existingByEmail = await userRepository.findOneByEmail(normalizedEmail);
    // Check if user with this mobile exists
    const existingByMobileRes = await db.query(`SELECT * FROM users WHERE mobile = $1`, [config.mobile]);
    const existingByMobile = existingByMobileRes.rows[0];

    let user;
    if (existingByEmail) {
      console.log(`Updating user by email: ${normalizedEmail}`);
      user = await userRepository.updateById(existingByEmail._id, {
        firstname: config.firstname,
        lastname: config.lastname,
        password: hashedPassword,
        role: config.role,
        is_email_verified: true,
        is_active: true,
        is_blocked: false,
      });
    } else if (existingByMobile) {
      console.log(`Updating user with existing mobile ${config.mobile} -> email: ${normalizedEmail}`);
      user = await userRepository.updateById(existingByMobile.id, {
        email: normalizedEmail,
        firstname: config.firstname,
        lastname: config.lastname,
        password: hashedPassword,
        role: config.role,
        is_email_verified: true,
        is_active: true,
        is_blocked: false,
      });
    } else {
      console.log(`Creating user: ${normalizedEmail} (Role: ${config.role})`);
      user = await userRepository.create({
        firstname: config.firstname,
        lastname: config.lastname,
        email: normalizedEmail,
        password: hashedPassword,
        mobile: config.mobile,
        role: config.role,
        is_email_verified: true,
        is_active: true,
        is_blocked: false,
      });
    }

    if (config.role === "merchant" && user) {
      const stores = await storeRepository.findByOwnerId(user._id);
      if (stores.length === 0) {
        console.log(`Creating store for merchant ${user.email}...`);
        await storeRepository.create({
          store_id: uuidv4(),
          store_name: config.storeName || "Merchant Store",
          owner_id: user._id,
          address: "Addis Ababa, Ethiopia",
        });
      }
    }
  }

  // Print all registered users
  const res = await db.query(`SELECT id, firstname, lastname, email, mobile, role, is_email_verified, is_active FROM users ORDER BY created_at DESC LIMIT 10`);
  console.log("\nCurrent Users in Database:");
  console.table(res.rows);

  console.log("\n✅ All 4 test users are ready!");
  process.exit(0);
}

seed().catch((err) => {
  console.error("❌ Seeding failed:", err);
  process.exit(1);
});
