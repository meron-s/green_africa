const path = require("path");
require("dotenv").config({ path: path.join(__dirname, ".env") });
const { pool } = require("./configure/wubFashionDB");
const slugify = require("slugify");

const realisticProducts = [
  {
    title: "Granular Urea 46% Nitrogen High-Yield Crop Fertilizer (50kg)",
    category: "Crop Nutrition & Soil Management",
    subcategory: "Inorganic & Chemical Fertilizers",
    description: "Premium agricultural-grade Granular Urea (46-0-0) designed for optimal nitrogen delivery across cereal crops, maize, wheat, and teff. Provides rapid greening and vigorous vegetative development. High purity and water-soluble granules suitable for broadcasting or side-dressing with minimal volatilization loss.",
    price: 2650.00,
    old_price: 3100.00,
    quantity: 250,
    sold: 42,
    totalrating: 4.9,
    images: [
      {
        public_id: "agri_urea_fertilizer_50kg",
        secure_url: "https://images.unsplash.com/photo-1585314062340-f1a5a7c9328d?auto=format&fit=crop&w=800&q=80"
      },
      {
        public_id: "agri_urea_field_app",
        secure_url: "https://images.unsplash.com/photo-1625246333195-78d9c38ad449?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Certified Hybrid Teff DZ-Cr-387 (Magna) Seed Pack (25kg)",
    category: "Seeds, Seedlings & Planting Material",
    subcategory: "Row Crops & Cereals",
    description: "Certified Grade-A Magna White Teff (DZ-Cr-387) seeds selected for high grain yield, excellent lodging resistance, and superior flour quality. Pre-treated with specialized fungicide seed dressing to ensure uniform germination and robust seedling emergence.",
    price: 1950.00,
    old_price: 2300.00,
    quantity: 120,
    sold: 38,
    totalrating: 4.8,
    images: [
      {
        public_id: "agri_teff_magna_seeds",
        secure_url: "https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Broad-Spectrum Mancozeb 80% WP Crop Protectant Fungicide (1kg)",
    category: "Crop Protection & Agrochemicals",
    subcategory: "Fungicides & Bactericides",
    description: "Protective agricultural fungicide with broad-spectrum contact activity for controlling early/late blight, downy mildew, and rusts on potatoes, tomatoes, onions, and field cereals. Multisite mode of action prevents fungal resistance build-up.",
    price: 880.00,
    old_price: 1050.00,
    quantity: 300,
    sold: 65,
    totalrating: 4.7,
    images: [
      {
        public_id: "agri_mancozeb_fungicide_1kg",
        secure_url: "https://images.unsplash.com/photo-1628352081506-83c43123ed6d?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Precision Drip Irrigation Kit 500m² Commercial Farm System",
    category: "Irrigation, Water Management & Solar Pumping",
    subcategory: "Surface & Sub-Surface Drip Irrigation",
    description: "Complete micro-irrigation package engineered for high-efficiency horticulture and vegetable farming. Includes 500 meters of UV-resistant pressure-compensated drip tape with 20cm emitter spacing, disc filter, screen valves, barbs, connectors, and main line piping.",
    price: 8900.00,
    old_price: 10500.00,
    quantity: 40,
    sold: 14,
    totalrating: 5.0,
    images: [
      {
        public_id: "agri_drip_irrigation_kit_500m",
        secure_url: "https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Enriched Bio-Humus & Organic Compost Soil Conditioner (50kg)",
    category: "Crop Nutrition & Soil Management",
    subcategory: "Organic & Bio-Fertilizers",
    description: "100% natural microbial-active compost and vermicompost blend. Enriches soil organic carbon, improves soil aeration, accelerates water retention, and supplies natural macro and micro nutrients for organic farming and degraded soils.",
    price: 750.00,
    old_price: 900.00,
    quantity: 400,
    sold: 85,
    totalrating: 4.9,
    images: [
      {
        public_id: "agri_organic_compost_50kg",
        secure_url: "https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Solar-Powered Submersible Borehole Water Pump Kit (1.5HP / 1100W)",
    category: "Irrigation, Water Management & Solar Pumping",
    subcategory: "Solar Energy Systems for Ag",
    description: "High-efficiency brushless DC solar water pumping system designed for off-grid irrigation and livestock water supply. Maximum head of 80m and flow rate up to 4.5 m³/hour. Includes stainless steel pump body, intelligent MPPT solar pump controller, water level sensors, and installation accessories.",
    price: 24500.00,
    old_price: 28000.00,
    quantity: 18,
    sold: 9,
    totalrating: 5.0,
    images: [
      {
        public_id: "agri_solar_water_pump_1100w",
        secure_url: "https://images.unsplash.com/photo-1509391365360-2e959784a276?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "High-Yield Hybrid Maize Seed BH-661 Certified (10kg)",
    category: "Seeds, Seedlings & Planting Material",
    subcategory: "Row Crops & Cereals",
    description: "Top-performing medium-to-late maturing certified hybrid white maize seed. High tolerance to drought stress, gray leaf spot, and maize streak virus. Potential yield of 90-115 quintals per hectare with excellent standability.",
    price: 1450.00,
    old_price: 1700.00,
    quantity: 180,
    sold: 54,
    totalrating: 4.8,
    images: [
      {
        public_id: "agri_hybrid_maize_bh661",
        secure_url: "https://images.unsplash.com/photo-1551754655-cd27e38d2076?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Heavy-Duty Agricultural Knapsack Manual Backpack Sprayer (16L)",
    category: "Farm Infrastructure, Protected Farming & Hardware",
    subcategory: "Small Manual & Mechanical Hand Tools",
    description: "Ergonomic 16-liter chemical backpack sprayer built with high-density UV-stabilized polypropylene tank. Equipped with stainless steel lance, brass trigger valve, multiple interchangeable nozzles (fan, cone, dual-spray), and comfortable padded shoulder straps.",
    price: 1350.00,
    old_price: 1600.00,
    quantity: 95,
    sold: 27,
    totalrating: 4.6,
    images: [
      {
        public_id: "agri_knapsack_sprayer_16l",
        secure_url: "https://images.unsplash.com/photo-1592417817098-8f3d6910985c?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Chelated Multi-Micronutrient Foliar Fertilizer Spray (1 Liter)",
    category: "Crop Nutrition & Soil Management",
    subcategory: "Foliar Nutrition & Chelated Micronutrients",
    description: "Balanced liquid chelated formula containing Zinc (Zn), Boron (B), Iron (Fe), Manganese (Mn), and Magnesium (Mg). Rapid leaf absorption prevents and cures nutrient deficiencies in coffee, fruits, vegetables, pulses, and grain crops.",
    price: 820.00,
    old_price: 980.00,
    quantity: 220,
    sold: 40,
    totalrating: 4.9,
    images: [
      {
        public_id: "agri_chelated_micronutrients_1l",
        secure_url: "https://images.unsplash.com/photo-1530836369250-ef72a3f5cda8?auto=format&fit=crop&w=800&q=80"
      }
    ]
  },
  {
    title: "Multi-Layer Hermetic Grain Storage Bags 100kg Capacity (Pack of 5)",
    category: "Post-Harvest, Processing & Crop Storage",
    subcategory: "Hermetic & Bulk Storage",
    description: "Triple-layer airtight hermetic storage bags engineered to eliminate post-harvest grain losses without using synthetic pesticides. Protects teff, wheat, maize, sorghum, beans, and coffee beans from weevils, insects, and mold damage for over 2 years.",
    price: 650.00,
    old_price: 800.00,
    quantity: 350,
    sold: 110,
    totalrating: 4.9,
    images: [
      {
        public_id: "agri_hermetic_storage_bags_100kg",
        secure_url: "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=800&q=80"
      }
    ]
  }
];

async function seedProducts() {
  const client = await pool.connect();
  try {
    console.log("=== Starting Realistic Agriculture Products Seeding ===");

    await client.query("BEGIN");

    // Alter legacy columns in products table so NOT NULL constraints don't block new inserts
    console.log("Ensuring table constraints for products...");
    await client.query(`
      DO $$ 
      BEGIN 
        IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'products' AND column_name = 'brand') THEN
          ALTER TABLE products ALTER COLUMN brand DROP NOT NULL;
          ALTER TABLE products ALTER COLUMN brand SET DEFAULT 'AgriStandard';
        END IF;
        IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'products' AND column_name = 'colors') THEN
          ALTER TABLE products ALTER COLUMN colors DROP NOT NULL;
          ALTER TABLE products ALTER COLUMN colors SET DEFAULT '[]'::jsonb;
        END IF;
        IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'products' AND column_name = 'tags') THEN
          ALTER TABLE products ALTER COLUMN tags DROP NOT NULL;
          ALTER TABLE products ALTER COLUMN tags SET DEFAULT '[]'::jsonb;
        END IF;
        IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'products' AND column_name = 'sizes') THEN
          ALTER TABLE products ALTER COLUMN sizes DROP NOT NULL;
          ALTER TABLE products ALTER COLUMN sizes SET DEFAULT '[]'::jsonb;
        END IF;
      END $$;
    `);

    // 1. Find or update user customer@gmail.com
    const userRes = await client.query(
      "SELECT id, firstname, lastname, email, role FROM users WHERE email = $1",
      ["customer@gmail.com"]
    );

    if (userRes.rows.length === 0) {
      throw new Error("User customer@gmail.com not found in database!");
    }

    const userId = userRes.rows[0].id;
    console.log(`Found customer user ID: ${userId} (${userRes.rows[0].email}, role: ${userRes.rows[0].role})`);

    // Ensure role is merchant so it appears in merchant list
    await client.query(
      "UPDATE users SET role = 'merchant', updated_at = NOW() WHERE id = $1",
      [userId]
    );
    console.log(`Updated user ${userRes.rows[0].email} to role 'merchant'`);

    // 2. Ensure store exists for customer@gmail.com
    let storeRes = await client.query(
      "SELECT id, store_name FROM stores WHERE owner_id = $1",
      [userId]
    );

    let storeId;
    if (storeRes.rows.length === 0) {
      const newStore = await client.query(
        `INSERT INTO stores (store_id, store_name, owner_id, address)
         VALUES (gen_random_uuid()::text, 'Customer Agri Farm Supplies', $1, 'Addis Ababa & Regional Hubs, Ethiopia')
         RETURNING id, store_name`,
        [userId]
      );
      storeId = newStore.rows[0].id;
      console.log(`Created new store '${newStore.rows[0].store_name}' (ID: ${storeId}) for customer@gmail.com`);
    } else {
      storeId = storeRes.rows[0].id;
      console.log(`Found existing store '${storeRes.rows[0].store_name}' (ID: ${storeId}) for customer@gmail.com`);
    }

    // 3. Delete all existing products (cascade removes carts & wishlists referencing them)
    console.log("Deleting all existing carts, wishlists, and products...");
    await client.query("DELETE FROM carts");
    await client.query("DELETE FROM wishlists");
    await client.query("DELETE FROM notifications WHERE product_id IS NOT NULL");
    const deleteRes = await client.query("DELETE FROM products");
    console.log(`Deleted ${deleteRes.rowCount} existing products.`);

    // 4. Insert 10 realistic agriculture products
    console.log("Inserting 10 new realistic agriculture products...");
    for (let i = 0; i < realisticProducts.length; i++) {
      const prod = realisticProducts[i];
      const slug = slugify(prod.title, { lower: true, strict: true });

      const insertRes = await client.query(
        `INSERT INTO products (
          title,
          slug,
          description,
          price,
          old_price,
          category,
          subcategory,
          brand,
          quantity,
          sold,
          postedbyuserid,
          store,
          product_approved,
          images,
          ratings,
          totalrating,
          reviews,
          colors,
          tags,
          sizes,
          created_at,
          updated_at
        ) VALUES (
          $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14::jsonb, $15::jsonb, $16, $17::jsonb, '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, NOW(), NOW()
        ) RETURNING id, title, price, category, subcategory, product_approved`,
        [
          prod.title,
          slug,
          prod.description,
          prod.price,
          prod.old_price,
          prod.category,
          prod.subcategory,
          "AgriStandard",
          prod.quantity,
          prod.sold,
          userId,
          storeId,
          "approved",
          JSON.stringify(prod.images),
          JSON.stringify([]),
          prod.totalrating,
          JSON.stringify([])
        ]
      );

      console.log(`[${i + 1}/10] Created Product: "${insertRes.rows[0].title}" | ETB ${insertRes.rows[0].price} | Category: ${insertRes.rows[0].category}`);
    }

    await client.query("COMMIT");
    console.log("=== All 10 Realistic Products Seeded Successfully! ===");

  } catch (error) {
    await client.query("ROLLBACK");
    console.error("Seeding failed:", error);
    process.exit(1);
  } finally {
    client.release();
    await pool.end();
  }
}

seedProducts();
