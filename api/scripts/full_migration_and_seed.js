const path = require("path");
require("dotenv").config({ path: path.join(__dirname, "..", ".env") });
const fs = require("fs");
const { Pool } = require("pg");
const bcrypt = require("bcryptjs");
const { v4: uuidv4 } = require("uuid");
const slugify = require("slugify");

const connectionString =
  process.env.Postgres_URL ||
  process.env.DATABASE_URL;

if (!connectionString) {
  console.error("Error: Postgres_URL or DATABASE_URL must be configured in .env");
  process.exit(1);
}

const pool = new Pool({
  connectionString,
  ssl: { rejectUnauthorized: false },
});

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
  },
];

const categoryData = [
  {
    category_name: "Crop Nutrition & Soil Management",
    subcategories: [
      "Inorganic / Chemical Fertilizers",
      "Organic Fertilizers & Compost",
      "Liquid & Foliar Fertilizers",
      "Soil Conditioners & Amendments",
    ],
  },
  {
    category_name: "Crop Protection & Agrochemicals",
    subcategories: [
      "Herbicides",
      "Insecticides & Pesticides",
      "Fungicides & Bactericides",
      "Application Equipment & PPE",
    ],
  },
  {
    category_name: "Seeds & Planting Material",
    subcategories: [
      "Cereal & Grain Seeds",
      "Vegetable & Horticulture Seeds",
      "Pulses & Legumes",
      "Seedlings & Rootstocks",
    ],
  },
  {
    category_name: "Tractors & Heavy Farm Machinery",
    subcategories: [
      "Tractors",
      "Soil Preparation Implements",
      "Planting & Harvesting Machinery",
      "Transport & Trailers",
    ],
  },
  {
    category_name: "Irrigation & Water Management",
    subcategories: [
      "Pumping Systems",
      "Drip Irrigation",
      "Sprinklers & Overhead Systems",
      "Plumbing, Pipes & Storage",
    ],
  },
  {
    category_name: "Post-Harvest Processing & Storage",
    subcategories: [
      "Hermetic & Storage Bags",
      "Grain Handling & Cleaning",
      "Primary Processing Equipment",
      "Packaging & Weighing",
    ],
  },
  {
    category_name: "Animal Health & Livestock Nutrition",
    subcategories: [
      "Animal Feed & Supplements",
      "Veterinary Supplies & Vaccines",
      "Livestock Hardware",
      "Breeding & Milking Equipment",
    ],
  },
  {
    category_name: "Farm Infrastructure & Greenhouse Supplies",
    subcategories: [
      "Greenhouse Construction",
      "Fencing & Security",
      "Nursery & Propagation",
    ],
  },
  {
    category_name: "Equipment Maintenance, Spare Parts & Tools",
    subcategories: [
      "Engine & Machinery Spares",
      "Manual Farm Tools",
      "Lubricants & Workshop Fluids",
    ],
  },
];

const rawProducts = [
  {
    "id": "prod-cn-001",
    "sku": "CN-FERT-001",
    "category": "Crop Nutrition & Soil Management",
    "category_slug": "crop-nutrition-soil-management",
    "subcategory": "Inorganic / Chemical Fertilizers",
    "subcategory_slug": "inorganic-chemical-fertilizers",
    "name": "Granular Urea 46% N (50 kg Bag)",
    "price": 38.5,
    "currency": "USD",
    "stock": 450,
    "unit": "50 kg bag",
    "image_url": "https://images.unsplash.com/photo-1585314062340-f1a5a7c9328d?auto=format&fit=crop&w=800&q=80",
    "description": "High-grade agricultural white prilled urea fertilizer for vegetative growth, top-dressing cereals, and field crops.",
    "specifications": {
      "nitrogen_content": "46%",
      "form": "Prilled Granules",
      "solubility": "100% Water Soluble",
      "weight": "50 kg"
    }
  },
  {
    "id": "prod-cn-002",
    "sku": "CN-ORG-002",
    "category": "Crop Nutrition & Soil Management",
    "category_slug": "crop-nutrition-soil-management",
    "subcategory": "Organic Fertilizers & Compost",
    "subcategory_slug": "organic-fertilizers-compost",
    "name": "Bio-Enriched Vermicompost (25 kg Bag)",
    "price": 14.0,
    "currency": "USD",
    "stock": 220,
    "unit": "25 kg bag",
    "image_url": "https://images.unsplash.com/photo-1628352081506-83c43123ed6d?auto=format&fit=crop&w=800&q=80",
    "description": "100% pure worm-cast organic matter loaded with beneficial soil microbes, humic acids, and natural trace elements.",
    "specifications": {
      "source": "Pure Earthworm Castings",
      "ph_range": "6.8 - 7.2",
      "organic_carbon": "18%",
      "weight": "25 kg"
    }
  },
  {
    "id": "prod-cn-003",
    "sku": "CN-FOL-003",
    "category": "Crop Nutrition & Soil Management",
    "category_slug": "crop-nutrition-soil-management",
    "subcategory": "Liquid & Foliar Fertilizers",
    "subcategory_slug": "liquid-foliar-fertilizers",
    "name": "Chelated Amino & Micronutrient Foliar Spray (1 L)",
    "price": 18.2,
    "currency": "USD",
    "stock": 115,
    "unit": "1 Liter bottle",
    "image_url": "https://images.unsplash.com/photo-1585314062604-1a357de8b000?auto=format&fit=crop&w=800&q=80",
    "description": "Balanced liquid chelated micronutrient formula with amino acids designed for rapid leaf absorption during flowering and fruit setting.",
    "specifications": {
      "composition": "Zn, Fe, Cu, Mn, B + 43% Organic Amino Acids",
      "volume": "1 Liter",
      "application_method": "Foliar Spray"
    }
  },
  {
    "id": "prod-cn-004",
    "sku": "CN-AMD-004",
    "category": "Crop Nutrition & Soil Management",
    "category_slug": "crop-nutrition-soil-management",
    "subcategory": "Soil Conditioners & Amendments",
    "subcategory_slug": "soil-conditioners-amendments",
    "name": "Dolomitic Agricultural Lime (50 kg Bag)",
    "price": 12.0,
    "currency": "USD",
    "stock": 300,
    "unit": "50 kg bag",
    "image_url": "https://images.unsplash.com/photo-1595855759920-86582396756a?auto=format&fit=crop&w=800&q=80",
    "description": "Finely ground calcium and magnesium carbonate powder engineered to neutralize acidic soils and optimize macro-nutrient uptake.",
    "specifications": {
      "neutralizing_value": "> 98%",
      "composition": "CaCO3 & MgCO3",
      "mesh_size": "100 mesh",
      "weight": "50 kg"
    }
  },
  {
    "id": "prod-cp-001",
    "sku": "CP-HERB-001",
    "category": "Crop Protection & Agrochemicals",
    "category_slug": "crop-protection-agrochemicals",
    "subcategory": "Herbicides",
    "subcategory_slug": "herbicides",
    "name": "Glyphosate 480 SL Non-Selective Herbicide (5 L)",
    "price": 42.0,
    "currency": "USD",
    "stock": 80,
    "unit": "5 Liter jug",
    "image_url": "https://images.unsplash.com/photo-1589923188900-85dae523342b?auto=format&fit=crop&w=800&q=80",
    "description": "Systemic translocated non-selective herbicide for total weed and grass clearance before plowing and seeding.",
    "specifications": {
      "active_ingredient": "Glyphosate 480 g/L SL",
      "action": "Systemic Non-Selective",
      "volume": "5 Liters"
    }
  },
  {
    "id": "prod-cp-002",
    "sku": "CP-INSECT-002",
    "category": "Crop Protection & Agrochemicals",
    "category_slug": "crop-protection-agrochemicals",
    "subcategory": "Insecticides & Pesticides",
    "subcategory_slug": "insecticides-pesticides",
    "name": "Lambdacyhalothrin 5% EC Broad-Spectrum Insecticide (1 L)",
    "price": 24.5,
    "currency": "USD",
    "stock": 140,
    "unit": "1 Liter bottle",
    "image_url": "https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=800&q=80",
    "description": "Fast-knockdown synthetic pyrethroid insecticide effective against armyworms, aphids, thrips, and bollworms.",
    "specifications": {
      "active_ingredient": "Lambda-cyhalothrin 50 g/L EC",
      "target_pests": "Armyworms, Aphids, Cutworms, Whiteflies",
      "volume": "1 Liter"
    }
  },
  {
    "id": "prod-cp-003",
    "sku": "CP-FUNG-003",
    "category": "Crop Protection & Agrochemicals",
    "category_slug": "crop-protection-agrochemicals",
    "subcategory": "Fungicides & Bactericides",
    "subcategory_slug": "fungicides-bactericides",
    "name": "Mancozeb 80% WP Protective Fungicide (1 kg)",
    "price": 11.75,
    "currency": "USD",
    "stock": 260,
    "unit": "1 kg pack",
    "image_url": "https://images.unsplash.com/photo-1592417817098-8f3d69102553?auto=format&fit=crop&w=800&q=80",
    "description": "Broad-spectrum contact protective fungicide for controlling early and late blight in potatoes, tomatoes, and powdery mildew.",
    "specifications": {
      "active_ingredient": "Mancozeb 800 g/kg WP",
      "formulation": "Wettable Powder",
      "weight": "1 kg"
    }
  },
  {
    "id": "prod-cp-004",
    "sku": "CP-PPE-004",
    "category": "Crop Protection & Agrochemicals",
    "category_slug": "crop-protection-agrochemicals",
    "subcategory": "Application Equipment & PPE",
    "subcategory_slug": "application-equipment-ppe",
    "name": "16-Liter Manual Backpack Knapsack Sprayer",
    "price": 29.0,
    "currency": "USD",
    "stock": 95,
    "unit": "Piece",
    "image_url": "https://images.unsplash.com/photo-1584483766114-2cea6facdf57?auto=format&fit=crop&w=800&q=80",
    "description": "Durable UV-resistant polyethylene knapsack tank equipped with brass trigger wand, pressure chamber, and 3 interchangeable nozzles.",
    "specifications": {
      "tank_capacity": "16 Liters",
      "operating_pressure": "0.2 - 0.4 MPa",
      "lance_material": "Telescopic Brass",
      "dry_weight": "3.2 kg"
    }
  },
  {
    "id": "prod-sd-001",
    "sku": "SD-CER-001",
    "category": "Seeds & Planting Material",
    "category_slug": "seeds-planting-material",
    "subcategory": "Cereal & Grain Seeds",
    "subcategory_slug": "cereal-grain-seeds",
    "name": "Certified Hybrid White Maize Seed (4 kg Pack)",
    "price": 15.5,
    "currency": "USD",
    "stock": 350,
    "unit": "4 kg bag",
    "image_url": "https://images.unsplash.com/photo-1551754655-cd27e38d2076?auto=format&fit=crop&w=800&q=80",
    "description": "High-yielding, drought-tolerant hybrid grain certified for mid-to-lowland altitudes with superior resistance to stalk lodging.",
    "specifications": {
      "germination_rate": "98%",
      "maturity_period": "120 - 135 days",
      "potential_yield": "7.5 - 9.0 Tons/Ha",
      "weight": "4 kg"
    }
  },
  {
    "id": "prod-sd-002",
    "sku": "SD-VEG-002",
    "category": "Seeds & Planting Material",
    "category_slug": "seeds-planting-material",
    "subcategory": "Vegetable & Horticulture Seeds",
    "subcategory_slug": "vegetable-horticulture-seeds",
    "name": "Determinate Red Cherry Tomato Seed Pack (100 mg / ~300 Seeds)",
    "price": 6.5,
    "currency": "USD",
    "stock": 190,
    "unit": "Seed packet",
    "image_url": "https://images.unsplash.com/photo-1592841200221-a6898f307baa?auto=format&fit=crop&w=800&q=80",
    "description": "High-yielding determinate tomato with firm, crack-resistant sweet cherry fruits, resistant to Fusarium and Verticillium wilts.",
    "specifications": {
      "purity": "99%",
      "germination_rate": "92%",
      "seed_count": "~300 seeds",
      "days_to_harvest": "65 - 75 days"
    }
  },
  {
    "id": "prod-sd-003",
    "sku": "SD-PULS-003",
    "category": "Seeds & Planting Material",
    "category_slug": "seeds-planting-material",
    "subcategory": "Pulses & Legumes",
    "subcategory_slug": "pulses-legumes",
    "name": "Certified Broad / Faba Bean Planting Seed (25 kg Bag)",
    "price": 28.0,
    "currency": "USD",
    "stock": 110,
    "unit": "25 kg bag",
    "image_url": "https://images.unsplash.com/photo-1515543237350-b3eea1ec8082?auto=format&fit=crop&w=800&q=80",
    "description": "Certified high-protein legume seed with aggressive nodulation for atmospheric nitrogen fixation and chocolate spot resistance.",
    "specifications": {
      "germination": "95%",
      "grain_type": "Faba / Broad Bean",
      "weight": "25 kg"
    }
  },
  {
    "id": "prod-sd-004",
    "sku": "SD-TREE-004",
    "category": "Seeds & Planting Material",
    "category_slug": "seeds-planting-material",
    "subcategory": "Seedlings & Rootstocks",
    "subcategory_slug": "seedlings-rootstocks",
    "name": "Grafted Hass Avocado Tree Seedling (Pot-Grown, 60 cm)",
    "price": 4.5,
    "currency": "USD",
    "stock": 500,
    "unit": "Potted seedling",
    "image_url": "https://images.unsplash.com/photo-1523348837708-15d4a09cfac2?auto=format&fit=crop&w=800&q=80",
    "description": "Vigorously growing grafted Hass avocado sapling on resistant local rootstock, coming into bearing in 2.5 to 3 years.",
    "specifications": {
      "variety": "Hass (Grafted)",
      "plant_height": "50 - 70 cm",
      "pot_type": "UV Nursery Polybag"
    }
  },
  {
    "id": "prod-mc-001",
    "sku": "MC-TRAC-001",
    "category": "Tractors & Heavy Farm Machinery",
    "category_slug": "tractors-heavy-farm-machinery",
    "subcategory": "Tractors",
    "subcategory_slug": "tractors",
    "name": "15 HP Diesel Two-Wheel Walking Tractor (Power Tiller)",
    "price": 1850.0,
    "currency": "USD",
    "stock": 6,
    "unit": "Unit",
    "image_url": "https://images.unsplash.com/photo-1592982537447-7440770cbfc9?auto=format&fit=crop&w=800&q=80",
    "description": "Water-cooled single-cylinder direct injection diesel power tiller with rotary cultivator and attached riding seat.",
    "specifications": {
      "engine_power": "15 HP (11.03 kW)",
      "starting_system": "Electric & Manual Hand-Crank",
      "fuel_type": "Diesel",
      "tilling_width": "800 - 1000 mm"
    }
  },
  {
    "id": "prod-mc-002",
    "sku": "MC-IMPL-002",
    "category": "Tractors & Heavy Farm Machinery",
    "category_slug": "tractors-heavy-farm-machinery",
    "subcategory": "Soil Preparation Implements",
    "subcategory_slug": "soil-preparation-implements",
    "name": "3-Bottom Heavy-Duty Disc Plow for 4WD Tractor",
    "price": 1200.0,
    "currency": "USD",
    "stock": 4,
    "unit": "Implement",
    "image_url": "https://images.unsplash.com/photo-1530267981375-f0de937f5f13?auto=format&fit=crop&w=800&q=80",
    "description": "Heavy-duty tractor mounted 3-disc plow with 26-inch borated alloy discs designed to cut through tough soil and roots without clogging.",
    "specifications": {
      "discs": "3 Boron Steel Discs (660 mm / 26 in)",
      "working_depth": "250 - 300 mm",
      "tractor_requirement": "45 - 65 HP",
      "hitch": "Category II 3-Point Linkage"
    }
  },
  {
    "id": "prod-mc-003",
    "sku": "MC-HARV-003",
    "category": "Tractors & Heavy Farm Machinery",
    "category_slug": "tractors-heavy-farm-machinery",
    "subcategory": "Planting & Harvesting Machinery",
    "subcategory_slug": "planting-harvesting-machinery",
    "name": "Mobile Diesel Multi-Crop Thresher Machine",
    "price": 2400.0,
    "currency": "USD",
    "stock": 3,
    "unit": "Machine",
    "image_url": "https://images.unsplash.com/photo-1595974482597-4b8da8879bc5?auto=format&fit=crop&w=800&q=80",
    "description": "High-output mobile grain thresher powered by an 8 HP diesel engine with blower fans for separating wheat, teff, barley, and sorghum chaff.",
    "specifications": {
      "capacity": "800 - 1200 kg/hour",
      "engine": "8 HP Air-cooled Diesel",
      "crops": "Wheat, Teff, Barley, Sorghum, Millet"
    }
  },
  {
    "id": "prod-mc-004",
    "sku": "MC-TRLR-004",
    "category": "Tractors & Heavy Farm Machinery",
    "category_slug": "tractors-heavy-farm-machinery",
    "subcategory": "Transport & Trailers",
    "subcategory_slug": "transport-trailers",
    "name": "3.5-Ton Single-Axle Hydraulic Tipping Farm Trailer",
    "price": 3100.0,
    "currency": "USD",
    "stock": 2,
    "unit": "Trailer",
    "image_url": "https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=800&q=80",
    "description": "Robust all-steel agricultural trailer featuring drop-down tailgates and a single-acting hydraulic tipping ram.",
    "specifications": {
      "payload_capacity": "3500 kg (3.5 Tons)",
      "bed_dimensions": "3.0 m x 1.8 m x 0.5 m",
      "tipping_angle": "45 degrees rear tip",
      "axle": "Single Heavy Axle with High-Flotation Tyres"
    }
  },
  {
    "id": "prod-ir-001",
    "sku": "IR-PUMP-001",
    "category": "Irrigation & Water Management",
    "category_slug": "irrigation-water-management",
    "subcategory": "Pumping Systems",
    "subcategory_slug": "pumping-systems",
    "name": "750W DC Solar Submersible Deep-Well Pump Kit",
    "price": 520.0,
    "currency": "USD",
    "stock": 18,
    "unit": "Complete kit",
    "image_url": "https://images.unsplash.com/photo-1509391365360-2e959784a276?auto=format&fit=crop&w=800&q=80",
    "description": "Solar powered deep-well submersible borehole pump system with smart MPPT controller for reliable off-grid farm irrigation.",
    "specifications": {
      "power_rating": "750W (1.0 HP)",
      "max_head": "80 meters",
      "max_flow": "3.5 m³/hour",
      "controller": "Integrated MPPT DC Controller"
    }
  },
  {
    "id": "prod-ir-002",
    "sku": "IR-DRIP-002",
    "category": "Irrigation & Water Management",
    "category_slug": "irrigation-water-management",
    "subcategory": "Drip Irrigation",
    "subcategory_slug": "drip-irrigation",
    "name": "16 mm Drip Irrigation Tape (500 m Coil, 20 cm Spacing)",
    "price": 85.0,
    "currency": "USD",
    "stock": 45,
    "unit": "500 m roll",
    "image_url": "https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?auto=format&fit=crop&w=800&q=80",
    "description": "Precision labyrinth emitter drip tape providing uniform water delivery directly to crop roots with minimal evaporation loss.",
    "specifications": {
      "diameter": "16 mm",
      "emitter_spacing": "20 cm",
      "discharge_rate": "2.0 L/hour per emitter",
      "roll_length": "500 meters"
    }
  },
  {
    "id": "prod-ir-003",
    "sku": "IR-SPRN-003",
    "category": "Irrigation & Water Management",
    "category_slug": "irrigation-water-management",
    "subcategory": "Sprinklers & Overhead Systems",
    "subcategory_slug": "sprinklers-overhead-systems",
    "name": "1.5-Inch Adjustable Impact Rain Gun Sprinkler Assembly",
    "price": 68.0,
    "currency": "USD",
    "stock": 35,
    "unit": "Unit",
    "image_url": "https://images.unsplash.com/photo-1563245372-f21724e3856d?auto=format&fit=crop&w=800&q=80",
    "description": "Long-range rotational brass impact sprinkler head designed for broad-acre overhead irrigation of pasture, maize, and sugarcane.",
    "specifications": {
      "inlet_size": "1.5 inch Female Thread",
      "spray_radius": "20 - 35 meters",
      "working_pressure": "2.0 - 5.0 Bar",
      "angle_rotation": "0 - 360 degrees adjustable"
    }
  },
  {
    "id": "prod-ir-004",
    "sku": "IR-PIPE-004",
    "category": "Irrigation & Water Management",
    "category_slug": "irrigation-water-management",
    "subcategory": "Plumbing, Pipes & Storage",
    "subcategory_slug": "plumbing-pipes-storage",
    "name": "50 mm PN10 HDPE Water Delivery Pipe (100 m Coil)",
    "price": 110.0,
    "currency": "USD",
    "stock": 25,
    "unit": "100 m coil",
    "image_url": "https://images.unsplash.com/photo-1541888946425-d0fbb18086f6?auto=format&fit=crop&w=800&q=80",
    "description": "High-density virgin polyethylene pipe for pressurized farm water delivery, buried mains, and high resistance to soil chemicals.",
    "specifications": {
      "outer_diameter": "50 mm",
      "pressure_rating": "PN10 (10 Bar)",
      "material": "PE100 Virgin High-Density Polyethylene",
      "length": "100 meters"
    }
  },
  {
    "id": "prod-ph-001",
    "sku": "PH-BAG-001",
    "category": "Post-Harvest Processing & Storage",
    "category_slug": "post-harvest-processing-storage",
    "subcategory": "Hermetic & Storage Bags",
    "subcategory_slug": "hermetic-storage-bags",
    "name": "PICS Hermetic Grain Storage Bag (100 kg Capacity)",
    "price": 2.75,
    "currency": "USD",
    "stock": 1200,
    "unit": "Bag",
    "image_url": "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=800&q=80",
    "description": "Triple-layer chemical-free hermetic grain storage bag that suffocates insect pests and prevents mold growth over long seasons.",
    "specifications": {
      "capacity": "100 kg (approx. 220 lbs)",
      "layers": "2 High-Density Polyethylene Liners + 1 Woven Sack",
      "shelf_life": "Up to 2+ years protection"
    }
  },
  {
    "id": "prod-ph-002",
    "sku": "PH-METR-002",
    "category": "Post-Harvest Processing & Storage",
    "category_slug": "post-harvest-processing-storage",
    "subcategory": "Grain Handling & Cleaning",
    "subcategory_slug": "grain-handling-cleaning",
    "name": "Digital Handheld Multi-Grain Moisture Meter",
    "price": 89.0,
    "currency": "USD",
    "stock": 40,
    "unit": "Piece",
    "image_url": "https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=800&q=80",
    "description": "Rapid digital probe moisture tester calibrated for 14 grain and seed varieties to prevent premature spoilage in silos.",
    "specifications": {
      "measuring_range": "3% - 35% moisture content",
      "accuracy": "± 0.5%",
      "supported_crops": "Maize, Wheat, Coffee, Soybeans, Rice, Sorghum",
      "display": "Backlit LCD"
    }
  },
  {
    "id": "prod-ph-003",
    "sku": "PH-MILL-003",
    "category": "Post-Harvest Processing & Storage",
    "category_slug": "post-harvest-processing-storage",
    "subcategory": "Primary Processing Equipment",
    "subcategory_slug": "primary-processing-equipment",
    "name": "Commercial Electric Hammer Mill Grinder (5.5 HP)",
    "price": 850.0,
    "currency": "USD",
    "stock": 5,
    "unit": "Unit",
    "image_url": "https://images.unsplash.com/photo-1581092335397-9583fe92d232?auto=format&fit=crop&w=800&q=80",
    "description": "High-speed grain and animal feed hammer mill with cyclone discharge collector and interchangeable screen sieves.",
    "specifications": {
      "electric_motor": "5.5 HP (4 kW) 3-Phase / 220-380V",
      "throughput_capacity": "350 - 500 kg/hour",
      "screens": "Includes 1.5mm, 3mm, and 5mm mesh sieves"
    }
  },
  {
    "id": "prod-ph-004",
    "sku": "PH-SCAL-004",
    "category": "Post-Harvest Processing & Storage",
    "category_slug": "post-harvest-processing-storage",
    "subcategory": "Packaging & Weighing",
    "subcategory_slug": "packaging-weighing",
    "name": "Electronic Industrial Platform Bench Scale (600 kg / 200 g)",
    "price": 95.0,
    "currency": "USD",
    "stock": 28,
    "unit": "Scale unit",
    "image_url": "https://images.unsplash.com/photo-1585338107529-13afc5f02586?auto=format&fit=crop&w=800&q=80",
    "description": "Heavy-duty non-slip checker-plate steel platform scale with digital LED readout and long-lasting rechargeable battery.",
    "specifications": {
      "max_capacity": "600 kg",
      "graduation": "200 g",
      "platform_size": "45 cm x 60 cm",
      "power_source": "AC 220V + Rechargeable Lead-Acid Battery"
    }
  },
  {
    "id": "prod-ah-001",
    "sku": "AH-FEED-001",
    "category": "Animal Health & Livestock Nutrition",
    "category_slug": "animal-health-livestock-nutrition",
    "subcategory": "Animal Feed & Supplements",
    "subcategory_slug": "animal-feed-supplements",
    "name": "High-Phosphorus Dairy Mineral Salt Lick Block (5 kg)",
    "price": 8.5,
    "currency": "USD",
    "stock": 160,
    "unit": "5 kg block",
    "image_url": "https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=800&q=80",
    "description": "Weatherproof enriched mineral salt block designed to optimize milk yield, fertility, and bone strength in cattle and goats.",
    "specifications": {
      "active_elements": "Sodium, Calcium, Phosphorus, Magnesium, Zinc, Selenium",
      "weight": "5 kg block with center hanging hole",
      "target": "Cattle, Sheep, Goats"
    }
  },
  {
    "id": "prod-ah-002",
    "sku": "AH-VET-002",
    "category": "Animal Health & Livestock Nutrition",
    "category_slug": "animal-health-livestock-nutrition",
    "subcategory": "Veterinary Supplies & Vaccines",
    "subcategory_slug": "veterinary-supplies-vaccines",
    "name": "Albendazole 2.5% Oral Suspension Livestock Dewormer (1 L)",
    "price": 14.5,
    "currency": "USD",
    "stock": 90,
    "unit": "1 Liter bottle",
    "image_url": "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=800&q=80",
    "description": "Broad-spectrum veterinary drench for the eradication of roundworms, lungworms, tapeworms, and adult liver flukes.",
    "specifications": {
      "active_ingredient": "Albendazole 25 mg/mL",
      "administration": "Oral Drenching",
      "volume": "1 Liter"
    }
  },
  {
    "id": "prod-ah-003",
    "sku": "AH-HDW-003",
    "category": "Animal Health & Livestock Nutrition",
    "category_slug": "animal-health-livestock-nutrition",
    "subcategory": "Livestock Hardware",
    "subcategory_slug": "livestock-hardware",
    "name": "Automatic Poultry Bell Drinker with Suspension Kit",
    "price": 9.0,
    "currency": "USD",
    "stock": 150,
    "unit": "Set",
    "image_url": "https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=800&q=80",
    "description": "Automatic self-filling poultry bell waterer with ballast balance chamber to eliminate litter wetness and supply 50 broilers/layers.",
    "specifications": {
      "capacity": "Serves 40 - 60 Birds",
      "diameter": "36 cm",
      "includes": "Valve assembly, 3m PVC water line, hanging cord & height adjuster"
    }
  },
  {
    "id": "prod-ah-004",
    "sku": "AH-MILK-004",
    "category": "Animal Health & Livestock Nutrition",
    "category_slug": "animal-health-livestock-nutrition",
    "subcategory": "Breeding & Milking Equipment",
    "subcategory_slug": "breeding-milking-equipment",
    "name": "Food-Grade Seamless Aluminum Milk Can (20 Liters)",
    "price": 44.0,
    "currency": "USD",
    "stock": 40,
    "unit": "Can",
    "image_url": "https://images.unsplash.com/photo-1527153857715-3908f2ae5e81?auto=format&fit=crop&w=800&q=80",
    "description": "Seamless polished aluminum dairy churn with clamp-down lid and sanitary food-grade silicone airtight gasket.",
    "specifications": {
      "capacity": "20 Liters",
      "material": "Anodized Food-Grade Aluminum Alloy",
      "lid_seal": "Hermetic Silicone Ring with Locking Clamps"
    }
  },
  {
    "id": "prod-if-001",
    "sku": "IF-GH-001",
    "category": "Farm Infrastructure & Greenhouse Supplies",
    "category_slug": "farm-infrastructure-greenhouse-supplies",
    "subcategory": "Greenhouse Construction",
    "subcategory_slug": "greenhouse-construction",
    "name": "UV-Stabilized 200-Micron Greenhouse Poly Film (8m x 30m)",
    "price": 260.0,
    "currency": "USD",
    "stock": 12,
    "unit": "Roll",
    "image_url": "https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?auto=format&fit=crop&w=800&q=80",
    "description": "Multi-layer thermal polyethylene greenhouse cover with anti-drip, anti-fog, and diffuse light transmission features.",
    "specifications": {
      "thickness": "200 Microns (8 Mil)",
      "dimensions": "8 meters wide x 30 meters long",
      "uv_protection": "3-Year UV Stabilization guarantee",
      "light_transmission": "88% PAR"
    }
  },
  {
    "id": "prod-if-002",
    "sku": "IF-FNC-002",
    "category": "Farm Infrastructure & Greenhouse Supplies",
    "category_slug": "farm-infrastructure-greenhouse-supplies",
    "subcategory": "Fencing & Security",
    "subcategory_slug": "fencing-security",
    "name": "High-Tensile Galvanized Barbed Wire (100 m Roll)",
    "price": 28.0,
    "currency": "USD",
    "stock": 85,
    "unit": "Roll",
    "image_url": "https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=800&q=80",
    "description": "Hot-dip galvanized double-strand high-tensile steel wire with four-point sharp barbs for farm boundary protection.",
    "specifications": {
      "wire_gauge": "14 Gauge (2.0 mm)",
      "roll_length": "100 meters",
      "barb_spacing": "10 cm (4 inches)",
      "coating": "Heavy Hot-Dip Galvanized"
    }
  },
  {
    "id": "prod-if-003",
    "sku": "IF-NUR-003",
    "category": "Farm Infrastructure & Greenhouse Supplies",
    "category_slug": "farm-infrastructure-greenhouse-supplies",
    "subcategory": "Nursery & Propagation",
    "subcategory_slug": "nursery-propagation",
    "name": "128-Cell Rigid Plastic Seedling Trays (Pack of 10)",
    "price": 15.0,
    "currency": "USD",
    "stock": 130,
    "unit": "Pack of 10",
    "image_url": "https://images.unsplash.com/photo-1523348837708-15d4a09cfac2?auto=format&fit=crop&w=800&q=80",
    "description": "Heavy-duty reusable polystyrene plug trays with bottom drainage vents for high-success vegetable and tree nursery propagation.",
    "specifications": {
      "cell_count": "128 cells per tray",
      "dimensions": "54 cm x 28 cm",
      "drainage": "Bottom perforated drainage holes",
      "quantity": "10 trays per bundle"
    }
  },
  {
    "id": "prod-eq-001",
    "sku": "EQ-SPAR-001",
    "category": "Equipment Maintenance, Spare Parts & Tools",
    "category_slug": "equipment-maintenance-spare-parts-tools",
    "subcategory": "Engine & Machinery Spares",
    "subcategory_slug": "engine-machinery-spares",
    "name": "Universal In-Line Diesel Engine Fuel Filter Unit",
    "price": 14.0,
    "currency": "USD",
    "stock": 80,
    "unit": "Piece",
    "image_url": "https://images.unsplash.com/photo-1486006920555-c77dce18193b?auto=format&fit=crop&w=800&q=80",
    "description": "Complete fuel filter sedimenter bowl with micro-paper filter cartridge compatible with 8 to 22 HP agricultural diesel engines.",
    "specifications": {
      "compatibility": "Single-cylinder diesel engines (Changfa, Jiangdong, Yanmar clones)",
      "filtration_rating": "10 Microns",
      "ports": "Dual inlet/outlet banjo fittings"
    }
  },
  {
    "id": "prod-eq-002",
    "sku": "EQ-TOOL-002",
    "category": "Equipment Maintenance, Spare Parts & Tools",
    "category_slug": "equipment-maintenance-spare-parts-tools",
    "subcategory": "Manual Farm Tools",
    "subcategory_slug": "manual-farm-tools",
    "name": "Drop-Forged High-Carbon Steel Jembe / Hoe Head (2.5 lbs)",
    "price": 7.5,
    "currency": "USD",
    "stock": 250,
    "unit": "Piece",
    "image_url": "https://images.unsplash.com/photo-1589923188900-85dae523342b?auto=format&fit=crop&w=800&q=80",
    "description": "Heavy-duty drop-forged carbon steel digging hoe head with heat-treated cutting edge and reinforced eye for timber handle fitment.",
    "specifications": {
      "blade_material": "Drop-forged High Carbon Steel",
      "weight": "2.5 lbs (1.13 kg)",
      "eye_diameter": "45 mm tapered socket"
    }
  },
  {
    "id": "prod-eq-003",
    "sku": "EQ-LUB-003",
    "category": "Equipment Maintenance, Spare Parts & Tools",
    "category_slug": "equipment-maintenance-spare-parts-tools",
    "subcategory": "Lubricants & Workshop Fluids",
    "subcategory_slug": "lubricants-workshop-fluids",
    "name": "SAE 15W-40 Super Tractor Diesel Engine Oil (20 L Drum)",
    "price": 78.0,
    "currency": "USD",
    "stock": 35,
    "unit": "20 Liter drum",
    "image_url": "https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?auto=format&fit=crop&w=800&q=80",
    "description": "Heavy-duty multi-grade diesel engine lubricant offering superior thermal stability, anti-wear protection, and soot dispersal in harsh dusty environments.",
    "specifications": {
      "viscosity_grade": "SAE 15W-40",
      "api_rating": "API CI-4 / SL",
      "volume": "20 Liters"
    }
  }
];

async function run() {
  console.log("=========================================");
  console.log("🚀 STARTING DATABASE MIGRATION & SEEDING");
  console.log("=========================================");
  console.log("Connecting to PostgreSQL...");
  const client = await pool.connect();

  try {
    // -----------------------------------------------------------------
    // 1. EXECUTE BASE SCHEMA
    // -----------------------------------------------------------------
    console.log("\n[1/5] Applying Base Schema (db/schema.sql)...");
    const schemaPath = path.join(__dirname, "..", "db", "schema.sql");
    const schemaSql = fs.readFileSync(schemaPath, "utf8");
    await client.query(schemaSql);
    console.log("✅ Base Schema applied successfully.");

    // -----------------------------------------------------------------
    // 2. EXECUTE CHAT SYSTEM MIGRATION
    // -----------------------------------------------------------------
    console.log("\n[2/5] Applying Chat System Migration (db/migrations/002_chat_system.sql)...");
    const chatMigrationPath = path.join(__dirname, "..", "db", "migrations", "002_chat_system.sql");
    if (fs.existsSync(chatMigrationPath)) {
      const chatSql = fs.readFileSync(chatMigrationPath, "utf8");
      await client.query(chatSql);
      console.log("✅ Chat System Migration applied successfully.");
    }

    // -----------------------------------------------------------------
    // 3. EXECUTE PERFORMANCE INDEXES
    // -----------------------------------------------------------------
    console.log("\n[3/5] Applying Performance Indexes (migrations/add_performance_indexes.sql)...");
    const indexesPath = path.join(__dirname, "..", "migrations", "add_performance_indexes.sql");
    if (fs.existsSync(indexesPath)) {
      const indexesSql = fs.readFileSync(indexesPath, "utf8");
      await client.query(indexesSql);
      console.log("✅ Performance Indexes applied successfully.");
    }

    // -----------------------------------------------------------------
    // 4. SEED USERS & STORES
    // -----------------------------------------------------------------
    console.log("\n[4/5] Registering & Seeding Core Users (Password: 12345678)...");
    let merchantUserId = null;
    let merchantStoreId = null;

    for (const u of targetUsers) {
      const hashedPassword = await bcrypt.hash(u.password, 10);
      const userRes = await client.query(
        `INSERT INTO users (
          id, email, password, role, firstname, lastname, mobile,
          is_email_verified, is_active, is_blocked, created_at, updated_at
        ) VALUES (
          gen_random_uuid(), $1, $2, $3, $4, $5, $6,
          true, true, false, NOW(), NOW()
        )
        ON CONFLICT (email) DO UPDATE SET
          password = EXCLUDED.password,
          role = EXCLUDED.role,
          firstname = EXCLUDED.firstname,
          lastname = EXCLUDED.lastname,
          mobile = EXCLUDED.mobile,
          is_email_verified = true,
          is_active = true,
          is_blocked = false,
          updated_at = NOW()
        RETURNING id, email, role;`,
        [u.email, hashedPassword, u.role, u.firstname, u.lastname, u.mobile]
      );

      const savedUser = userRes.rows[0];
      console.log(`   ✓ User: ${savedUser.email} (${savedUser.role}) [ID: ${savedUser.id}]`);

      if (u.role === "merchant") {
        merchantUserId = savedUser.id;

        // Check or create store
        const existingStore = await client.query(
          "SELECT id, store_name FROM stores WHERE owner_id = $1 LIMIT 1",
          [merchantUserId]
        );

        if (existingStore.rows.length > 0) {
          merchantStoreId = existingStore.rows[0].id;
          console.log(`   ✓ Store exists: "${existingStore.rows[0].store_name}" [ID: ${merchantStoreId}]`);
        } else {
          const storeRes = await client.query(
            `INSERT INTO stores (
              id, store_id, store_name, owner_id, address, created_at, updated_at
            ) VALUES (
              gen_random_uuid(), $1, $2, $3, $4, NOW(), NOW()
            ) RETURNING id, store_name;`,
            [uuidv4(), u.storeName || "Merchant Store", merchantUserId, "Addis Ababa, Ethiopia"]
          );
          merchantStoreId = storeRes.rows[0].id;
          console.log(`   ✓ Created Store: "${storeRes.rows[0].store_name}" [ID: ${merchantStoreId}]`);
        }
      }
    }

    // -----------------------------------------------------------------
    // 5. SEED CATEGORIES & SUBCATEGORIES
    // -----------------------------------------------------------------
    console.log("\n[5/5] Seeding Categories & Subcategories...");
    
    // Ensure columns and constraints are adjusted for subcategories
    await client.query("ALTER TABLE product_categories ALTER COLUMN postedbyuserid DROP NOT NULL;");
    await client.query("ALTER TABLE product_subcategories ADD COLUMN IF NOT EXISTS category TEXT;");
    await client.query("ALTER TABLE product_subcategories ALTER COLUMN postedbyuserid DROP NOT NULL;");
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

    // Clean existing categories & subcategories to avoid stale duplicates
    await client.query("DELETE FROM product_subcategories;");
    await client.query("DELETE FROM product_categories;");

    let catCount = 0;
    let subCatCount = 0;

    for (const item of categoryData) {
      await client.query(
        `INSERT INTO product_categories (title, postedbyuserid, created_at, updated_at)
         VALUES ($1, $2, NOW(), NOW())
         ON CONFLICT (title) DO NOTHING;`,
        [item.category_name, merchantUserId]
      );
      catCount++;

      for (const sub of item.subcategories) {
        await client.query(
          `INSERT INTO product_subcategories (title, category, postedbyuserid, created_at, updated_at)
           VALUES ($1, $2, $3, NOW(), NOW());`,
          [sub, item.category_name, merchantUserId]
        );
        subCatCount++;
      }
    }
    console.log(`   ✓ Seeded ${catCount} categories and ${subCatCount} subcategories.`);

    // -----------------------------------------------------------------
    // 6. SEED PRODUCTS UNDER MERCHANT
    // -----------------------------------------------------------------
    console.log("\n[6/6] Seeding Agricultural Products under Merchant Store...");

    // Clean existing products to have a fresh state
    await client.query("DELETE FROM products;");

    let productCount = 0;
    for (const p of rawProducts) {
      const productSlug = slugify(p.name, { lower: true, strict: true }) + "-" + p.id;
      const imagesJson = JSON.stringify([
        {
          public_id: p.sku || p.id,
          secure_url: p.image_url,
        },
      ]);
      const oldPrice = p.price ? +(p.price * 1.18).toFixed(2) : 100.0;

      await client.query(
        `INSERT INTO products (
          id, title, slug, description, price, old_price,
          category, subcategory, quantity, sold, postedbyuserid, store,
          product_approved, images, ratings, totalrating, reviews,
          created_at, updated_at
        ) VALUES (
          gen_random_uuid(), $1, $2, $3, $4, $5,
          $6, $7, $8, 0, $9, $10,
          'approved', $11, '[]'::jsonb, 5.0, '[]'::jsonb,
          NOW(), NOW()
        )
        ON CONFLICT (slug) DO UPDATE SET
          title = EXCLUDED.title,
          description = EXCLUDED.description,
          price = EXCLUDED.price,
          old_price = EXCLUDED.old_price,
          category = EXCLUDED.category,
          subcategory = EXCLUDED.subcategory,
          quantity = EXCLUDED.quantity,
          postedbyuserid = EXCLUDED.postedbyuserid,
          store = EXCLUDED.store,
          images = EXCLUDED.images,
          updated_at = NOW();`,
        [
          p.name,
          productSlug,
          p.description,
          p.price,
          oldPrice,
          p.category,
          p.subcategory,
          p.stock,
          merchantUserId,
          merchantStoreId,
          imagesJson,
        ]
      );
      productCount++;
    }
    console.log(`   ✓ Seeded ${productCount} products successfully!`);

    console.log("\n=========================================");
    console.log("🎉 ALL MIGRATIONS AND SEEDING COMPLETED!");
    console.log("=========================================");
  } catch (err) {
    console.error("❌ Migration error:", err);
    throw err;
  } finally {
    client.release();
    await pool.end();
  }
}

run()
  .then(() => process.exit(0))
  .catch(() => process.exit(1));
