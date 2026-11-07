const path = require("path");
require("dotenv").config({ path: path.join(__dirname, "..", ".env") });
const { pool } = require("../configure/wubFashionDB");
const bcrypt = require("bcrypt");
const slugify = require("slugify");

const merchantsData = [
  {
    key: "M1",
    firstname: "Dawit",
    lastname: "Tadesse",
    username: "dawit_tech",
    email: "dawit.tech@greenafrica.et",
    passwordPlain: "Merchant@2026!",
    mobile: "+251911234567",
    address: "Bole Sheger Bldg & Merkato, Addis Ababa",
    storeName: "Addis Electronics & Mobile Hub",
    storeIdStr: "addis-electronics-mobile-hub"
  },
  {
    key: "M2",
    firstname: "Yonas",
    lastname: "Bekele",
    username: "yonas_motors",
    email: "yonas.motors@greenafrica.et",
    passwordPlain: "Merchant@2026!",
    mobile: "+251912345678",
    address: "Teklehaymanot & Kality, Addis Ababa",
    storeName: "Ethio Drive Motors & Teklehaymanot Parts",
    storeIdStr: "ethio-drive-motors"
  },
  {
    key: "M3",
    firstname: "Bethlehem",
    lastname: "Girma",
    username: "bethlehem_realty",
    email: "bethlehem.realty@greenafrica.et",
    passwordPlain: "Merchant@2026!",
    mobile: "+251913456789",
    address: "Bole Atlas & CMC Michael, Addis Ababa",
    storeName: "Abyssinia Living & Premier Realty",
    storeIdStr: "abyssinia-living-realty"
  },
  {
    key: "M4",
    firstname: "Kassahun",
    lastname: "Tefera",
    username: "kassahun_farms",
    email: "kassahun.farms@greenafrica.et",
    passwordPlain: "Merchant@2026!",
    mobile: "+251914567890",
    address: "Addis Ababa Fresh Produce Terminal",
    storeName: "Green Valley Fresh Produce & Commercial",
    storeIdStr: "green-valley-fresh-produce"
  }
];

const productsData = [
  // Merchant 1 (Products 1-12)
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Mobile Phones",
    title: "Samsung Galaxy S24 Ultra 512GB Gray",
    brand: "Samsung",
    price: 145000,
    old_price: 160000,
    quantity: 15,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?auto=format&fit=crop&w=600&q=80",
    description: "Premium flagship Samsung Galaxy S24 Ultra with 512GB storage, titanium frame, built-in S-Pen, and 200MP AI camera system."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Mobile Phones",
    title: "Apple iPhone 15 Pro Max 256GB",
    brand: "Apple",
    price: 165000,
    old_price: 178000,
    quantity: 14,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1695048133142-1a20484d2569?auto=format&fit=crop&w=600&q=80",
    description: "Apple iPhone 15 Pro Max 256GB in Natural Titanium with dual physical SIM support, A17 Pro chip, and 5x optical telephoto camera."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Tablets & iPads",
    title: "Apple iPad 10th Gen 64GB Blue",
    brand: "Apple",
    price: 58000,
    old_price: 64000,
    quantity: 18,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?auto=format&fit=crop&w=600&q=80",
    description: "10.9-inch Liquid Retina display, A14 Bionic chip, landscape 12MP front camera, USB-C connectivity, and Apple Pencil support."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Tablets & iPads",
    title: "Samsung Galaxy Tab A9 Plus 4G",
    brand: "Samsung",
    price: 34000,
    old_price: 38000,
    quantity: 20,
    rating: 4.7,
    image: "https://images.unsplash.com/photo-1561154464-82e9adf32764?auto=format&fit=crop&w=600&q=80",
    description: "11.0-inch 90Hz display tablet with 64GB storage, quad speakers, and 4G LTE SIM slot compatible with Ethio Telecom and Safaricom."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Smart Watches & Trackers",
    title: "Apple Watch Series 9 GPS 45mm",
    brand: "Apple",
    price: 46000,
    old_price: 52000,
    quantity: 15,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?auto=format&fit=crop&w=600&q=80",
    description: "Apple Watch Series 9 with Midnight Aluminum case, S9 SiP, brighter always-on display, Double Tap gesture, and health sensors."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Smart Watches & Trackers",
    title: "Oraimo Watch 4 Plus Smart Calling",
    brand: "Oraimo",
    price: 4800,
    old_price: 5500,
    quantity: 60,
    rating: 4.6,
    image: "https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=600&q=80",
    description: "1.96-inch HD display smartwatch with wireless Bluetooth calling, 100+ sports modes, 24-hour heart rate monitoring, and 7-day battery."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Mobile Phone Accessories",
    title: "Oraimo 10000mAh Dual USB Power Bank",
    brand: "Oraimo",
    price: 1850,
    old_price: 2200,
    quantity: 80,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1609592806899-72f10b7ee875?auto=format&fit=crop&w=600&q=80",
    description: "Compact high-speed dual output 10,000mAh portable charger with LED battery indicator and multi-protect safety system."
  },
  {
    merchantKey: "M1",
    category: "Phones & Tablets",
    subcategory: "Mobile Phone Accessories",
    title: "Anker 20W Fast USB C Charger",
    brand: "Anker",
    price: 2400,
    old_price: 2800,
    quantity: 100,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1583863788434-e58a36330cf0?auto=format&fit=crop&w=600&q=80",
    description: "Ultra-compact Anker PowerPort III 20W USB-C fast wall adapter engineered for iPhones, Samsung Galaxy, and iPads."
  },
  {
    merchantKey: "M1",
    category: "Electronics",
    subcategory: "Laptops & Computers",
    title: "HP 15 Intel Core i5 Laptop",
    brand: "HP",
    price: 62000,
    old_price: 68000,
    quantity: 15,
    rating: 4.7,
    image: "https://images.unsplash.com/photo-1593642632823-8f785ba67e45?auto=format&fit=crop&w=600&q=80",
    description: "HP 15-inch Full HD laptop powered by Intel Core i5 12th Generation, 8GB DDR4 RAM, 512GB NVMe SSD, and long-lasting battery."
  },
  {
    merchantKey: "M1",
    category: "Electronics",
    subcategory: "Laptops & Computers",
    title: "Apple MacBook Air M2 256GB SSD",
    brand: "Apple",
    price: 125000,
    old_price: 138000,
    quantity: 8,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=600&q=80",
    description: "13.6-inch Liquid Retina display MacBook Air with M2 chip, 8GB unified memory, 256GB SSD, MagSafe charging, and 18-hour battery."
  },
  {
    merchantKey: "M1",
    category: "Electronics",
    subcategory: "TVs, Audio & Home Theatre",
    title: "Hisense 55 Inch 4K Smart TV",
    brand: "Hisense",
    price: 58000,
    old_price: 65000,
    quantity: 12,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?auto=format&fit=crop&w=600&q=80",
    description: "Hisense 55-inch 4K UHD HDR Frameless Smart Google TV with built-in digital satellite receiver, Dolby Vision, and YouTube/Netflix."
  },
  {
    merchantKey: "M1",
    category: "Electronics",
    subcategory: "TVs, Audio & Home Theatre",
    title: "Sony High Power Bluetooth Party Speaker",
    brand: "Sony",
    price: 38000,
    old_price: 42000,
    quantity: 10,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1545454675-3531b543be5d?auto=format&fit=crop&w=600&q=80",
    description: "Sony MHC-V13 high-power audio entertainment system with Jet Bass Booster, multicolor party lights, and Bluetooth connectivity."
  },

  // Merchant 2 (Products 13-24)
  {
    merchantKey: "M2",
    category: "Electronics",
    subcategory: "Cameras, Drones & Optics",
    title: "Sony Alpha A7 III Camera Kit",
    brand: "Sony",
    price: 175000,
    old_price: 195000,
    quantity: 6,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&w=600&q=80",
    description: "24.2MP full-frame mirrorless camera paired with 28-70mm OSS lens kit, 4K HDR video, 5-axis image stabilization, and dual SD slots."
  },
  {
    merchantKey: "M2",
    category: "Electronics",
    subcategory: "Cameras, Drones & Optics",
    title: "DJI Mini 3 Pro Drone Combo",
    brand: "DJI",
    price: 95000,
    old_price: 108000,
    quantity: 5,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1508614589041-895b88991e3e?auto=format&fit=crop&w=600&q=80",
    description: "Lightweight sub-249g foldable camera drone with 4K/60fps HDR video, true vertical shooting, obstacle sensing, and DJI RC smart controller."
  },
  {
    merchantKey: "M2",
    category: "Electronics",
    subcategory: "Video Games & Consoles",
    title: "Sony PlayStation 5 Slim 1TB Console",
    brand: "Sony",
    price: 85000,
    old_price: 92000,
    quantity: 15,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1606813907291-d86efa9b94db?auto=format&fit=crop&w=600&q=80",
    description: "Next-gen Sony PlayStation 5 Slim disc console with ultra-high speed 1TB SSD, ray tracing, 4K gaming, and DualSense controller."
  },
  {
    merchantKey: "M2",
    category: "Electronics",
    subcategory: "Video Games & Consoles",
    title: "Sony PS5 DualSense Black Wireless Controller",
    brand: "Sony",
    price: 9500,
    old_price: 11000,
    quantity: 35,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1578303512597-81e6cc155b3e?auto=format&fit=crop&w=600&q=80",
    description: "Official Sony PS5 DualSense wireless controller in Midnight Black with haptic feedback, dynamic adaptive triggers, and built-in mic."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Cars & SUVs",
    title: "Suzuki Dzire GLX 1.2L Automatic 2023",
    brand: "Suzuki",
    price: 3450000,
    old_price: 3650000,
    quantity: 4,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1549399573-9e32ba270045?auto=format&fit=crop&w=600&q=80",
    description: "Brand new 00km Suzuki Dzire GLX 1.2L petrol sedan with automatic transmission, push start, touch screen infotainment, and great fuel economy."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Cars & SUVs",
    title: "Toyota RAV4 2022 XLE AWD Petrol",
    brand: "Toyota",
    price: 8800000,
    old_price: 9200000,
    quantity: 2,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=600&q=80",
    description: "Low mileage Toyota RAV4 XLE 2.5L All-Wheel Drive with sunroof, alloy wheels, blind spot monitoring, and clean plate 3 registration."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Motorcycles & Scooters",
    title: "Bajaj Boxer 150 HD Commercial Motorcycle",
    brand: "Bajaj",
    price: 260000,
    old_price: 280000,
    quantity: 12,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=600&q=80",
    description: "Reliable commercial workhorse Bajaj Boxer 150cc HD with heavy-duty luggage rack, rugged suspension, and unmatched fuel efficiency."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Motorcycles & Scooters",
    title: "TVS HLX 150cc Delivery Motor Bike",
    brand: "TVS",
    price: 250000,
    old_price: 270000,
    quantity: 10,
    rating: 4.7,
    image: "https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?auto=format&fit=crop&w=600&q=80",
    description: "TVS HLX 150cc delivery motorcycle with electric start, USB phone charger, dual spring suspension, and robust alloy wheels."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Trucks & Commercial Vehicles",
    title: "Isuzu NPR 4.5 Ton Cargo Truck",
    brand: "Isuzu",
    price: 4600000,
    old_price: 4900000,
    quantity: 3,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?auto=format&fit=crop&w=600&q=80",
    description: "Isuzu NPR 4.5-ton payload long chassis cargo truck (የጭነት አይሱዙ) with 4HK1 diesel engine and reinforced cargo bed."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Trucks & Commercial Vehicles",
    title: "Sinotruk Howo 371 Tipper Dump Truck",
    brand: "Sinotruk",
    price: 7800000,
    old_price: 8200000,
    quantity: 2,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1586191582152-6ff8825e373b?auto=format&fit=crop&w=600&q=80",
    description: "Heavy duty 10-wheeler Sinotruk Howo 371hp tipper dump truck (ሲኖትራክ) with 18 CBM hydraulic tipping box."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Vehicle Parts & Accessories",
    title: "Triangle 215 65 R16 Car Tyres",
    brand: "Triangle",
    price: 68000,
    old_price: 76000,
    quantity: 25,
    rating: 4.7,
    image: "https://images.unsplash.com/photo-1578844251758-2f71da64c96f?auto=format&fit=crop&w=600&q=80",
    description: "Complete set of 4 Triangle 215/65 R16 all-season steel belted radial tyres designed for Ethiopian road durability."
  },
  {
    merchantKey: "M2",
    category: "Vehicles",
    subcategory: "Vehicle Parts & Accessories",
    title: "Solite Maintenance Free Car Battery 70Ah",
    brand: "Solite",
    price: 14500,
    old_price: 16500,
    quantity: 40,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=600&q=80",
    description: "Genuine Solite Korean 12V 70Ah sealed maintenance-free calcium automotive battery with cold-cranking performance."
  },

  // Merchant 3 (Products 25-36)
  {
    merchantKey: "M3",
    category: "Home, Furniture & Appliances",
    subcategory: "Living Room & Bedroom Furniture",
    title: "Solid Hardwood 6 Chair Dining Table Set",
    brand: "Abyssinia Wood",
    price: 85000,
    old_price: 96000,
    quantity: 5,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=600&q=80",
    description: "Locally handcrafted solid Ethiopian Wanza hardwood 6-seater dining table set with cushioned chairs and lacquer finish."
  },
  {
    merchantKey: "M3",
    category: "Home, Furniture & Appliances",
    subcategory: "Living Room & Bedroom Furniture",
    title: "Modern L Shaped 7 Seater Sofa Set",
    brand: "Addis Comfort",
    price: 78000,
    old_price: 88000,
    quantity: 6,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=600&q=80",
    description: "Spacious 7-seater sectional corner sofa set crafted with high-density foam, durable stain-resistant fabric, and accent cushions."
  },
  {
    merchantKey: "M3",
    category: "Home, Furniture & Appliances",
    subcategory: "Kitchen & Home Appliances",
    title: "Beko 380L Inverter No Frost Refrigerator",
    brand: "Beko",
    price: 82000,
    old_price: 92000,
    quantity: 10,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1571175443880-49e1d25b2bc5?auto=format&fit=crop&w=600&q=80",
    description: "Energy-efficient Beko 380-liter double door refrigerator with ProSmart Inverter compressor and Active Fresh Blue Light."
  },
  {
    merchantKey: "M3",
    category: "Home, Furniture & Appliances",
    subcategory: "Kitchen & Home Appliances",
    title: "Westpoint 4 Burner Gas Stove Oven",
    brand: "Westpoint",
    price: 36000,
    old_price: 41000,
    quantity: 15,
    rating: 4.7,
    image: "https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?auto=format&fit=crop&w=600&q=80",
    description: "Dual fuel cooker with 3 gas burners, 1 electric hotplate, spacious thermostat-controlled gas oven, and glass top lid."
  },
  {
    merchantKey: "M3",
    category: "Home, Furniture & Appliances",
    subcategory: "Home Decor, Rugs & Lighting",
    title: "Handwoven Pure Wool Ethiopian Area Rug",
    brand: "Dorze Woven",
    price: 26000,
    old_price: 30000,
    quantity: 12,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1600121848594-d8644e57abab?auto=format&fit=crop&w=600&q=80",
    description: "Handcrafted 2x3 meter pure sheep wool area rug featuring authentic traditional Ethiopian Saba geometric border patterns."
  },
  {
    merchantKey: "M3",
    category: "Home, Furniture & Appliances",
    subcategory: "Home Decor, Rugs & Lighting",
    title: "Traditional Ethiopian Coffee Ceremony Set Complete",
    brand: "Habesha Cultural",
    price: 6500,
    old_price: 7500,
    quantity: 30,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?auto=format&fit=crop&w=600&q=80",
    description: "Complete cultural Ethiopian coffee set including carved wooden Rekebot table, traditional clay Jebena pot, and 12 porcelain Sini cups."
  },
  {
    merchantKey: "M3",
    category: "Property",
    subcategory: "Houses & Apartments for Rent",
    title: "Furnished 3 Bedroom Apartment in Bole",
    brand: "Bole Residences",
    price: 95000,
    old_price: 110000,
    quantity: 1,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=600&q=80",
    description: "Luxury 3-bedroom fully furnished apartment in Bole Atlas with automatic backup generator, 10,000L reserve water tank, and 24/7 security."
  },
  {
    merchantKey: "M3",
    category: "Property",
    subcategory: "Houses & Apartments for Rent",
    title: "Modern 2 Bedroom Condo in CMC",
    brand: "Tsehay Real Estate",
    price: 42000,
    old_price: 48000,
    quantity: 2,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=600&q=80",
    description: "Contemporary 2-bedroom unfurnished apartment in Tsehay Real Estate CMC compound with elevator, balcony, and dedicated parking."
  },
  {
    merchantKey: "M3",
    category: "Property",
    subcategory: "Houses & Apartments for Sale",
    title: "Modern G 2 Luxury Villa House",
    brand: "Premier Homes",
    price: 58000000,
    old_price: 62000000,
    quantity: 1,
    rating: 5.0,
    image: "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=600&q=80",
    description: "Modern G+2 luxury residential villa in Sarbet on a 450 sqm plot with 5 en-suite bedrooms, modern kitchen, landscaped garden, and maid quarters."
  },
  {
    merchantKey: "M3",
    category: "Property",
    subcategory: "Houses & Apartments for Sale",
    title: "Finished 3 Bedroom Apartment in Ayat",
    brand: "Ayat Real Estate",
    price: 16800000,
    old_price: 18500000,
    quantity: 2,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=600&q=80",
    description: "140 sqm fully finished 3-bedroom apartment in Ayat gated residential compound with clean title deed and underground water well."
  },
  {
    merchantKey: "M3",
    category: "Property",
    subcategory: "Land & Plots",
    title: "500 sqm Residential Plot in Legetafo",
    brand: "Legetafo Land",
    price: 6800000,
    old_price: 7500000,
    quantity: 2,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=600&q=80",
    description: "Prime 500 sqm residential building plot located in Legetafo villa zone with authenticated legal title deed (ካርታ) and utility access."
  },
  {
    merchantKey: "M3",
    category: "Property",
    subcategory: "Land & Plots",
    title: "1000 sqm Commercial Plot in Dukem",
    brand: "Dukem Industrial",
    price: 11500000,
    old_price: 12800000,
    quantity: 1,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1473448912268-2022ce9509d8?auto=format&fit=crop&w=600&q=80",
    description: "1,000 sqm commercial and logistics-ready plot on the main Dukem-Bishoftu highway corridor with industrial power connection."
  },

  // Merchant 4 (Products 37-48)
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Citrus Fruits",
    title: "Fresh Sweet Organic Oranges 20kg Crate",
    brand: "Fresh Farm",
    price: 2400,
    old_price: 2800,
    quantity: 180,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=600&q=80",
    description: "Freshly harvested sweet and juicy Valencia oranges packed in heavy-duty 20kg wooden crates suitable for retail and juicing."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Citrus Fruits",
    title: "Fresh Juicy Yellow Lemons 15kg Crate",
    brand: "Fresh Farm",
    price: 1800,
    old_price: 2100,
    quantity: 140,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1590502593747-42a996133562?auto=format&fit=crop&w=600&q=80",
    description: "Naturally grown aromatic yellow lemons and green limes packed fresh in 15kg ventilated crates with high vitamin C content."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Tropical & Exotic Fruits",
    title: "Sweet Fresh Cavendish Bananas 30kg Crate",
    brand: "Fresh Produce",
    price: 2100,
    old_price: 2400,
    quantity: 250,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=600&q=80",
    description: "Farm-direct naturally ripened Cavendish sweet bananas packed in 30kg wholesale wooden crates for supermarkets and households."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Tropical & Exotic Fruits",
    title: "Fresh Creamy Butter Avocados 20kg Crate",
    brand: "Fresh Produce",
    price: 2600,
    old_price: 3000,
    quantity: 160,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=600&q=80",
    description: "Rich, creamy export-grade butter avocados and sweet golden papayas selected fresh and packed in 20kg protective crates."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Fresh Berries & Melons",
    title: "Sweet Seedless Red Watermelons 5 Pieces",
    brand: "Green Harvest",
    price: 2500,
    old_price: 2900,
    quantity: 120,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1587049352846-4a222e784d38?auto=format&fit=crop&w=600&q=80",
    description: "Bundle of 5 large field-ripened sweet seedless watermelons (approx. 45kg total) with crisp texture and deep red flesh."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Fresh Berries & Melons",
    title: "Fresh Organic Red Strawberries 10 Punnets",
    brand: "Green Harvest",
    price: 1950,
    old_price: 2300,
    quantity: 70,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=600&q=80",
    description: "Handpicked fresh sweet red strawberries packed in 10 clear punnets (2.5kg net weight) under cold-chain temperature control."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Apples, Pears & Stone Fruits",
    title: "Crisp Fresh Red Apples 15kg Crate",
    brand: "Highland Fresh",
    price: 4200,
    old_price: 4800,
    quantity: 60,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=600&q=80",
    description: "Grade-A crisp red Gala apples harvested from organic highland orchards, packed in cushioned 15kg export cartons."
  },
  {
    merchantKey: "M4",
    category: "Fruits",
    subcategory: "Apples, Pears & Stone Fruits",
    title: "Fresh Sweet Peaches 10kg Fruit Carton",
    brand: "Highland Fresh",
    price: 2200,
    old_price: 2600,
    quantity: 80,
    rating: 4.7,
    image: "https://images.unsplash.com/photo-1595158774585-97dc64616e0e?auto=format&fit=crop&w=600&q=80",
    description: "Seasonal fresh sweet peaches and golden guavas packed carefully in 10kg padded fruit crates."
  },
  {
    merchantKey: "M4",
    category: "Home, Furniture & Appliances",
    subcategory: "Bedding, Bath & Organizers",
    title: "Kangaroo Foam Queen Size Orthopedic Mattress",
    brand: "Kangaroo Foam",
    price: 32000,
    old_price: 36000,
    quantity: 15,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1584100936595-c0654b55a2e2?auto=format&fit=crop&w=600&q=80",
    description: "Authentic Kangaroo Foam Queen size (150x200cm, 20cm thickness) high-density orthopedic medical mattress with quilted breathable cover."
  },
  {
    merchantKey: "M4",
    category: "Home, Furniture & Appliances",
    subcategory: "Bedding, Bath & Organizers",
    title: "Natural Bamboo 4 Tier Bathroom Shelf",
    brand: "Natural Living",
    price: 5500,
    old_price: 6400,
    quantity: 25,
    rating: 4.8,
    image: "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&w=600&q=80",
    description: "Eco-friendly moisture-resistant natural bamboo 4-tier standing storage rack for bathroom towels, toiletries, and home organization."
  },
  {
    merchantKey: "M4",
    category: "Property",
    subcategory: "Commercial Property & Offices",
    title: "Finished Commercial Office Space in Kazanchis",
    brand: "Kazanchis Plaza",
    price: 160000,
    old_price: 180000,
    quantity: 2,
    rating: 4.9,
    image: "https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=600&q=80",
    description: "200 sqm modern open-space partitioned commercial office floor in Kazanchis with high-speed fiber internet, generator, and elevator."
  },
  {
    merchantKey: "M4",
    category: "Property",
    subcategory: "Commercial Property & Offices",
    title: "Ground Floor Retail Showroom in Bole",
    brand: "Bole Edna Plaza",
    price: 220000,
    old_price: 250000,
    quantity: 1,
    rating: 5.0,
    image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?auto=format&fit=crop&w=600&q=80",
    description: "150 sqm high-visibility ground floor glass showroom on main Bole Road with high pedestrian foot-traffic and dedicated customer parking."
  }
];

async function seedMerchantsAndProducts() {
  const client = await pool.connect();
  try {
    console.log("=== 1. Starting Transaction for Merchants & Products Seeding ===");
    await client.query("BEGIN;");

    // 1. Verify / Create Merchants
    const merchantMap = {}; // key -> { user, store }

    for (const m of merchantsData) {
      console.log(`Processing merchant: ${m.email}...`);
      let userRes = await client.query("SELECT id, email, role FROM users WHERE LOWER(email) = LOWER($1)", [m.email]);
      let userId;

      const salt = await bcrypt.genSalt(10);
      const hashedPassword = await bcrypt.hash(m.passwordPlain, salt);

      if (userRes.rows.length > 0) {
        userId = userRes.rows[0].id;
        console.log(`  -> Existing user found (ID: ${userId}). Updating profile and role...`);
        await client.query(
          `UPDATE users SET
            firstname = $1,
            lastname = $2,
            username = $3,
            mobile = $4,
            address = $5,
            role = 'merchant',
            is_email_verified = true,
            is_active = true,
            password = $6,
            updated_at = NOW()
          WHERE id = $7`,
          [m.firstname, m.lastname, m.username, m.mobile, m.address, hashedPassword, userId]
        );
      } else {
        console.log(`  -> Creating new merchant user...`);
        const insertUserRes = await client.query(
          `INSERT INTO users (
            firstname, lastname, username, email, password, mobile, address, role,
            is_email_verified, is_active, is_blocked, created_at, updated_at
          ) VALUES (
            $1, $2, $3, $4, $5, $6, $7, 'merchant',
            true, true, false, NOW(), NOW()
          ) RETURNING id, email, role`,
          [m.firstname, m.lastname, m.username, m.email.toLowerCase(), hashedPassword, m.mobile, m.address]
        );
        userId = insertUserRes.rows[0].id;
        console.log(`  -> Created user with ID: ${userId}`);
      }

      // Check or create store
      let storeRes = await client.query("SELECT id, store_name FROM stores WHERE owner_id = $1", [userId]);
      let storeId;

      if (storeRes.rows.length > 0) {
        storeId = storeRes.rows[0].id;
        console.log(`  -> Existing store found (ID: ${storeId}). Updating store name...`);
        await client.query(
          `UPDATE stores SET store_name = $1, address = $2, updated_at = NOW() WHERE id = $3`,
          [m.storeName, m.address, storeId]
        );
      } else {
        console.log(`  -> Creating store "${m.storeName}"...`);
        const insertStoreRes = await client.query(
          `INSERT INTO stores (
            store_name, store_id, address, owner_id, created_at, updated_at
          ) VALUES (
            $1, $2, $3, $4, NOW(), NOW()
          ) RETURNING id, store_name`,
          [m.storeName, m.storeIdStr, m.address, userId]
        );
        storeId = insertStoreRes.rows[0].id;
        console.log(`  -> Created store with ID: ${storeId}`);
      }

      merchantMap[m.key] = {
        userId,
        storeId,
        storeName: m.storeName
      };
    }

    console.log("\n=== 2. Inserting 48 Products Across 24 Subcategories ===");
    let insertedCount = 0;

    for (const p of productsData) {
      const merchant = merchantMap[p.merchantKey];
      if (!merchant) {
        throw new Error(`Merchant key ${p.merchantKey} not found in map!`);
      }

      // Ensure slug uniqueness
      const baseSlug = slugify(p.title, { lower: true, strict: true });
      const uniqueSuffix = Math.random().toString(36).substring(2, 7);
      const slug = `${baseSlug}-${uniqueSuffix}`;

      const imagePayload = [
        {
          public_id: `prod_${baseSlug}`,
          url: p.image
        }
      ];

      const insertProdQuery = `
        INSERT INTO products (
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
          $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13,
          $14::jsonb, '[]'::jsonb, $15, '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[]'::jsonb,
          NOW(), NOW()
        ) RETURNING id, title, price, category, subcategory;
      `;

      const values = [
        p.title,
        slug,
        p.description,
        p.price,
        p.old_price,
        p.category,
        p.subcategory,
        p.brand,
        p.quantity,
        Math.floor(Math.random() * 20) + 5, // random sold count
        merchant.userId,
        merchant.storeId,
        "approved",
        JSON.stringify(imagePayload),
        p.rating || 4.8
      ];

      const res = await client.query(insertProdQuery, values);
      insertedCount++;
      const wordCount = p.title.trim().split(/\s+/).length;
      console.log(`[${insertedCount}/48] (${wordCount} words) Inserted "${res.rows[0].title}" | ETB ${res.rows[0].price} | [${res.rows[0].category} -> ${res.rows[0].subcategory}] | Merchant: ${merchant.storeName}`);
    }

    await client.query("COMMIT;");
    console.log(`\n🎉 SUCCESS! Successfully seeded 4 merchants, 4 stores, and ${insertedCount} products into PostgreSQL!`);

    // Verification check
    console.log("\n=== 3. Verification Summary ===");
    const countByCat = await client.query(`
      SELECT category, subcategory, COUNT(*) as product_count
      FROM products
      GROUP BY category, subcategory
      ORDER BY category, subcategory;
    `);
    console.log(`Total active subcategories with products: ${countByCat.rows.length}`);
    console.table(countByCat.rows);

    const countByMerchant = await client.query(`
      SELECT s.store_name, u.email, COUNT(p.id) as product_count
      FROM products p
      JOIN stores s ON s.id = p.store
      JOIN users u ON u.id = p.postedbyuserid
      GROUP BY s.store_name, u.email
      ORDER BY product_count DESC;
    `);
    console.log("\nProducts per Merchant:");
    console.table(countByMerchant.rows);

  } catch (err) {
    await client.query("ROLLBACK;");
    console.error("Seeding failed and rolled back:", err);
    process.exit(1);
  } finally {
    client.release();
    await pool.end();
  }
}

seedMerchantsAndProducts();

