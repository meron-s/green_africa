const path = require("path");
require("dotenv").config({ path: path.join(__dirname, "..", ".env") });
const fs = require("fs");
const cloudinary = require("../configure/cloudinary");
const { pool } = require("../configure/wubFashionDB");

const categoriesData = [
  {
    title: "Vehicles",
    iconFile: "cat_vehicles.png",
    subcategories: [
      "Cars & SUVs",
      "Motorcycles & Scooters",
      "Trucks & Commercial Vehicles",
      "Vehicle Parts & Accessories"
    ]
  },
  {
    title: "Property",
    iconFile: "cat_property.png",
    subcategories: [
      "Houses & Apartments for Rent",
      "Houses & Apartments for Sale",
      "Land & Plots",
      "Commercial Property & Offices"
    ]
  },
  {
    title: "Phones & Tablets",
    iconFile: "cat_phones.png",
    subcategories: [
      "Mobile Phones",
      "Tablets & iPads",
      "Smart Watches & Trackers",
      "Mobile Phone Accessories"
    ]
  },
  {
    title: "Electronics",
    iconFile: "cat_electronics.png",
    subcategories: [
      "Laptops & Computers",
      "TVs, Audio & Home Theatre",
      "Cameras, Drones & Optics",
      "Video Games & Consoles"
    ]
  },
  {
    title: "Home, Furniture & Appliances",
    iconFile: "cat_furniture.png",
    subcategories: [
      "Living Room & Bedroom Furniture",
      "Kitchen & Home Appliances",
      "Home Decor, Rugs & Lighting",
      "Bedding, Bath & Organizers"
    ]
  },
  {
    title: "Fruits",
    iconFile: "cat_fruits.png",
    subcategories: [
      "Citrus Fruits",
      "Tropical & Exotic Fruits",
      "Fresh Berries & Melons",
      "Apples, Pears & Stone Fruits"
    ]
  }
];

const ICONS_DIR = path.resolve(__dirname, "..", "..", "App", "assets", "images", "categories");

async function uploadToCloudinary(filePath, categoryTitle) {
  const publicId = `category_${categoryTitle.toLowerCase().replace(/[^a-z0-9]/g, "_")}_${Date.now()}`;
  return new Promise((resolve, reject) => {
    cloudinary.uploader.upload(
      filePath,
      {
        folder: "green_africa_categories",
        public_id: publicId,
        resource_type: "image",
        transformation: [
          { width: 512, height: 512, crop: "fill", gravity: "center" },
          { quality: "auto:best" },
          { fetch_format: "auto" }
        ]
      },
      (err, result) => {
        if (err) {
          console.error(`Cloudinary upload failed for ${categoryTitle}:`, err);
          return reject(err);
        }
        console.log(`✓ Uploaded ${categoryTitle} -> ${result.secure_url}`);
        resolve(result.secure_url);
      }
    );
  });
}

async function seedCategories() {
  const client = await pool.connect();
  try {
    console.log("=== 1. Starting Cloudinary Uploads for 6 Categories ===");
    const uploadedCategories = [];

    for (const cat of categoriesData) {
      const iconPath = path.join(ICONS_DIR, cat.iconFile);
      if (!fs.existsSync(iconPath)) {
        throw new Error(`Icon file not found: ${iconPath}`);
      }
      console.log(`Uploading ${cat.iconFile} for ${cat.title}...`);
      const secureUrl = await uploadToCloudinary(iconPath, cat.title);
      uploadedCategories.push({
        ...cat,
        imageUrl: secureUrl
      });
    }

    console.log("\n=== 2. Seeding Database (product_categories & product_subcategories) ===");
    await client.query("BEGIN");

    // Clear old categories & subcategories
    console.log("Clearing existing category tables...");
    await client.query("DELETE FROM product_subcategories;");
    await client.query("DELETE FROM product_categories;");

    // Fetch an admin user id if available
    const userRes = await client.query(
      "SELECT id FROM users WHERE role IN ('admin', 'superAdmin') ORDER BY created_at ASC LIMIT 1"
    );
    const defaultUserId = userRes.rows.length ? userRes.rows[0].id : null;

    let totalCats = 0;
    let totalSubs = 0;

    for (const cat of uploadedCategories) {
      const insertCatRes = await client.query(
        `INSERT INTO product_categories (title, image, postedbyuserid, created_at, updated_at)
         VALUES ($1, $2, $3, NOW(), NOW())
         RETURNING id, title, image`,
        [cat.title, cat.imageUrl, defaultUserId]
      );
      totalCats++;
      const savedCat = insertCatRes.rows[0];
      console.log(`+ Category [${savedCat.title}] inserted with image: ${savedCat.image}`);

      for (const sub of cat.subcategories) {
        await client.query(
          `INSERT INTO product_subcategories (title, category, postedbyuserid, created_at, updated_at)
           VALUES ($1, $2, $3, NOW(), NOW())`,
          [sub, cat.title, defaultUserId]
        );
        totalSubs++;
      }
    }

    await client.query("COMMIT");
    console.log(`\n🎉 SUCCESS! Seeded ${totalCats} categories and ${totalSubs} subcategories into database.`);

    // Verify insertion
    const verifyRes = await client.query("SELECT id, title, image FROM product_categories ORDER BY created_at ASC");
    console.log("\nVerified Database Categories:");
    console.table(verifyRes.rows);

    const verifySubs = await client.query("SELECT category, count(*) FROM product_subcategories GROUP BY category");
    console.log("\nVerified Subcategories count per Category:");
    console.table(verifySubs.rows);

  } catch (err) {
    await client.query("ROLLBACK");
    console.error("Seeding failed, rolled back:", err);
  } finally {
    client.release();
    await pool.end();
  }
}

seedCategories();
