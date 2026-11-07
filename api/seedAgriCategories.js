const path = require("path");
require("dotenv").config({ path: path.join(__dirname, ".env") });
const { pool } = require("./configure/wubFashionDB");

const agriCategories = [
  {
    category_name: "Crop Nutrition & Soil Management",
    subcategories: [
      "Inorganic & Chemical Fertilizers",
      "Organic & Bio-Fertilizers",
      "Foliar Nutrition & Chelated Micronutrients",
      "Soil Conditioners & pH Amendments",
      "Hydroponic & Controlled-Environment Nutrients",
    ],
  },
  {
    category_name: "Crop Protection & Agrochemicals",
    subcategories: [
      "Herbicides (Weed Management)",
      "Insecticides & Nematicides",
      "Fungicides & Bactericides",
      "Biological Control & Biopesticides",
      "Adjuvants, Surfactants & Wetting Agents",
      "Pesticide Safety & Chemical Handling",
    ],
  },
  {
    category_name: "Seeds, Seedlings & Planting Material",
    subcategories: [
      "Row Crops & Cereals",
      "Legumes, Pulses & Oilseeds",
      "Horticultural & Vegetable Seeds",
      "Forage & Pasture Seeds",
      "Seedlings, Tubers & Vegetative Propagules",
      "Seed Treatments & Inoculants",
    ],
  },
  {
    category_name: "Tractors, Heavy Machinery & Implements",
    subcategories: [
      "Tractors & Power Units",
      "Primary & Secondary Tillage Implements",
      "Planting, Seeding & Fertilizing Machinery",
      "Crop Maintenance & Spraying Machinery",
      "Harvesting, Shelling & Threshing Equipment",
      "Haulage & Material Handling",
    ],
  },
  {
    category_name: "Irrigation, Water Management & Solar Pumping",
    subcategories: [
      "Surface & Sub-Surface Drip Irrigation",
      "Sprinklers & Overhead Systems",
      "Water Pumps & Pumping Stations",
      "Solar Energy Systems for Ag",
      "Filtration, Fertigation & Flow Control",
      "Water Storage & Containment",
    ],
  },
  {
    category_name: "Post-Harvest, Processing & Crop Storage",
    subcategories: [
      "Hermetic & Bulk Storage",
      "Grain Drying & Moisture Analysis",
      "Cleaning, Grading & Sorting Machinery",
      "Milling & Value-Addition Equipment",
      "Packaging & Bag Stitching",
    ],
  },
  {
    category_name: "Animal Health, Livestock Nutrition & Aquaculture",
    subcategories: [
      "Compound Feeds & Blends",
      "Feed Additives, Premixes & Supplements",
      "Veterinary Pharmaceuticals & Vaccines",
      "Livestock Husbandry Hardware",
      "Identification, Diagnostics & Artificial Insemination (A.I.)",
    ],
  },
  {
    category_name: "Farm Infrastructure, Protected Farming & Hardware",
    subcategories: [
      "Greenhouses & Protected Cultivation",
      "Small Manual & Mechanical Hand Tools",
      "Ag-Sensing, Soil Testing & Precision Farming",
      "Perimeter Fencing & Structural Hardware",
    ],
  },
  {
    category_name: "Equipment Spare Parts, Wear Items & Maintenance",
    subcategories: [
      "Engine & Transmission Components",
      "Ground-Engaging Wear Parts",
      "Hydraulics & Power Take-Off (PTO)",
      "Tires, Rims & Traction Hardware",
      "Lubricants, Greases & Operational Fluids",
    ],
  },
];

async function seedAgriCategories() {
  const client = await pool.connect();
  try {
    console.log("Starting agricultural categories & subcategories seed...");

    await client.query("BEGIN");

    // 1. Ensure category column and nullable postedbyuserid
    await client.query(`
      ALTER TABLE product_categories 
        ALTER COLUMN postedbyuserid DROP NOT NULL;
    `);

    await client.query(`
      ALTER TABLE product_subcategories 
        ADD COLUMN IF NOT EXISTS category TEXT,
        ALTER COLUMN postedbyuserid DROP NOT NULL;
    `);

    // 2. Remove unique constraint on subcategory title if it was globally unique so different categories can have specific subcategories if needed
    await client.query(`
      DO $$
      BEGIN
        IF EXISTS (
          SELECT 1 FROM pg_constraint 
          WHERE conname = 'product_subcategories_title_key'
        ) THEN
          ALTER TABLE product_subcategories DROP CONSTRAINT product_subcategories_title_key;
        END IF;
      END $$;
    `);

    // 3. Clear old categories and subcategories
    console.log("Deleting old categories and subcategories...");
    await client.query("DELETE FROM product_subcategories;");
    await client.query("DELETE FROM product_categories;");

    // 4. Find default admin user if one exists
    const userRes = await client.query("SELECT id FROM users WHERE role IN ('admin', 'superAdmin') LIMIT 1");
    const defaultUserId = userRes.rows.length ? userRes.rows[0].id : null;

    // 5. Insert new categories and subcategories
    let totalCats = 0;
    let totalSubCats = 0;

    for (const item of agriCategories) {
      const catRes = await client.query(
        `INSERT INTO product_categories (title, postedbyuserid, created_at, updated_at)
         VALUES ($1, $2, NOW(), NOW())
         RETURNING id, title`,
        [item.category_name, defaultUserId]
      );
      totalCats++;

      for (const subName of item.subcategories) {
        await client.query(
          `INSERT INTO product_subcategories (title, category, postedbyuserid, created_at, updated_at)
           VALUES ($1, $2, $3, NOW(), NOW())`,
          [subName, item.category_name, defaultUserId]
        );
        totalSubCats++;
      }
    }

    await client.query("COMMIT");
    console.log(`Successfully seeded ${totalCats} categories and ${totalSubCats} subcategories!`);
  } catch (err) {
    await client.query("ROLLBACK");
    console.error("Error seeding categories:", err);
  } finally {
    client.release();
    await pool.end();
  }
}

seedAgriCategories();
