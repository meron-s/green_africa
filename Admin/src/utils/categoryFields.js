export const CATEGORY_KEYS = {
  VEHICLE: "vehicle",
  PROPERTY: "property",
  PHONE: "phone",
  ELECTRONICS: "electronics",
  FURNITURE: "furniture",
  FRUIT: "fruit",
  GENERAL: "general",
};

export const normalizeCategoryKey = (category = "") => {
  const c = String(category || "").toLowerCase();
  if (c.includes("vehicle") || c.includes("car") || c.includes("motorcycle") || c.includes("truck")) {
    return CATEGORY_KEYS.VEHICLE;
  }
  if (c.includes("property") || c.includes("house") || c.includes("apartment") || c.includes("land") || c.includes("real estate")) {
    return CATEGORY_KEYS.PROPERTY;
  }
  if (c.includes("phone") || c.includes("tablet") || c.includes("mobile") || c.includes("ipad")) {
    return CATEGORY_KEYS.PHONE;
  }
  if (c.includes("electronic") || c.includes("laptop") || c.includes("camera") || c.includes("tv") || c.includes("console")) {
    return CATEGORY_KEYS.ELECTRONICS;
  }
  if (c.includes("furniture") || c.includes("home") || c.includes("appliance") || c.includes("sofa") || c.includes("decor")) {
    return CATEGORY_KEYS.FURNITURE;
  }
  if (c.includes("fruit") || c.includes("vegetable") || c.includes("agri") || c.includes("harvest") || c.includes("produce") || c.includes("grain") || c.includes("coffee")) {
    return CATEGORY_KEYS.FRUIT;
  }
  return CATEGORY_KEYS.GENERAL;
};

export const getDefaultUnit = (category = "") => {
  const key = normalizeCategoryKey(category);
  switch (key) {
    case CATEGORY_KEYS.VEHICLE:
      return "vehicle";
    case CATEGORY_KEYS.PROPERTY:
      return "property";
    case CATEGORY_KEYS.PHONE:
    case CATEGORY_KEYS.ELECTRONICS:
      return "item";
    case CATEGORY_KEYS.FURNITURE:
      return "item";
    case CATEGORY_KEYS.FRUIT:
      return "kg";
    default:
      return "item";
  }
};

export const getCategoryHeading = (category = "") => {
  const key = normalizeCategoryKey(category);
  switch (key) {
    case CATEGORY_KEYS.VEHICLE:
      return "Vehicle Details";
    case CATEGORY_KEYS.PROPERTY:
      return "Property Details";
    case CATEGORY_KEYS.PHONE:
      return "Device Specifications";
    case CATEGORY_KEYS.ELECTRONICS:
      return "Technical Specifications";
    case CATEGORY_KEYS.FURNITURE:
      return "Furniture & Appliance Details";
    case CATEGORY_KEYS.FRUIT:
      return "Produce & Harvest Details";
    default:
      return "Product Specifications";
  }
};

export const getPriceUnitOptions = (category = "") => {
  const key = normalizeCategoryKey(category);
  switch (key) {
    case CATEGORY_KEYS.VEHICLE:
      return ["vehicle", "item", "set"];
    case CATEGORY_KEYS.PROPERTY:
      return ["property", "month", "sqm", "year"];
    case CATEGORY_KEYS.PHONE:
    case CATEGORY_KEYS.ELECTRONICS:
      return ["item", "unit", "piece", "set"];
    case CATEGORY_KEYS.FURNITURE:
      return ["item", "set", "piece"];
    case CATEGORY_KEYS.FRUIT:
      return ["kg", "crate", "box", "bunch", "carton", "10 Punnets", "piece"];
    default:
      return ["item", "kg", "unit", "set", "piece"];
  }
};

export const getCategoryFieldDefs = (category = "") => {
  const key = normalizeCategoryKey(category);

  switch (key) {
    case CATEGORY_KEYS.VEHICLE:
      return [
        { key: "brand", label: "Make / Brand", placeholder: "e.g., Toyota, Isuzu, Suzuki", required: true },
        { key: "model", label: "Model", placeholder: "e.g., Hilux Double Cab, RAV4, Dzire", required: true },
        { key: "year", label: "Year of Manufacture", placeholder: "e.g., 2023, 2022" },
        { key: "mileage", label: "Mileage", placeholder: "e.g., 18,500 km or 0 km (Brand New)" },
        {
          key: "fuelType",
          label: "Fuel Type",
          type: "select",
          options: ["Petrol", "Diesel", "Hybrid", "Electric", "Other"],
        },
        {
          key: "transmission",
          label: "Transmission",
          type: "select",
          options: ["Automatic", "Manual", "AMT", "CVT", "Other"],
        },
        { key: "engine", label: "Engine / Displacement", placeholder: "e.g., 2.8L Turbo Diesel, 1.2L DualJet" },
        {
          key: "condition",
          label: "Condition",
          type: "select",
          options: ["Brand New", "Foreign Used (Clean)", "Ethiopian Used", "Refurbished"],
        },
        { key: "location", label: "Vehicle Location", placeholder: "e.g., Addis Ababa, Bole" },
      ];

    case CATEGORY_KEYS.PROPERTY:
      return [
        {
          key: "propertyType",
          label: "Property Type",
          type: "select",
          options: [
            "Residential Apartment",
            "G+2 Luxury Villa House",
            "Commercial Showroom / Retail",
            "Commercial Office Space",
            "Residential Condominium",
            "Industrial & Commercial Land Plot",
            "Residential Villa Plot",
            "Warehouse / Depot",
            "Other",
          ],
        },
        { key: "location", label: "Location / Neighborhood", placeholder: "e.g., Bole Medhanealem, Addis Ababa", required: true },
        { key: "area", label: "Total Area / Size", placeholder: "e.g., 145 m², 500 sqm", required: true },
        {
          key: "bedrooms",
          label: "Bedrooms",
          placeholder: "e.g., 3 Bedrooms or N/A",
        },
        {
          key: "bathrooms",
          label: "Bathrooms",
          placeholder: "e.g., 2 Bathrooms, 3 Restrooms",
        },
        { key: "features", label: "Key Features & Amenities", placeholder: "e.g., Parking, Elevator, Backup Generator, Balcony", fullWidth: true },
        { key: "legalDetails", label: "Ownership / Legal Status", placeholder: "e.g., Full Title Deed (Carta), Leasehold, Bank Loan Feasible", fullWidth: true },
      ];

    case CATEGORY_KEYS.PHONE:
      return [
        { key: "brand", label: "Brand", placeholder: "e.g., Apple, Samsung, Xiaomi, Tecno", required: true },
        { key: "model", label: "Model", placeholder: "e.g., iPhone 15 Pro Max, Galaxy S24 Ultra", required: true },
        {
          key: "storage",
          label: "Internal Storage",
          type: "select",
          options: ["64GB", "128GB", "256GB", "512GB", "1TB", "N/A"],
        },
        {
          key: "ram",
          label: "RAM",
          type: "select",
          options: ["4GB", "6GB", "8GB", "12GB", "16GB", "N/A"],
        },
        {
          key: "condition",
          label: "Condition",
          type: "select",
          options: ["Brand New Sealed", "Open Box", "Refurbished", "Used (Excellent)", "Used (Good)"],
        },
        { key: "batteryHealth", label: "Battery Health / Capacity", placeholder: "e.g., 100%, 5000 mAh" },
      ];

    case CATEGORY_KEYS.ELECTRONICS:
      return [
        { key: "brand", label: "Brand / Manufacturer", placeholder: "e.g., Sony, HP, Hisense, Apple, DJI", required: true },
        { key: "model", label: "Model / Series", placeholder: "e.g., 15-fd000, 55A6K, PlayStation 5", required: true },
        {
          key: "condition",
          label: "Condition",
          type: "select",
          options: ["Brand New Sealed", "Brand New in Box", "Refurbished", "Used (Like New)", "Used"],
        },
        { key: "warranty", label: "Warranty Details", placeholder: "e.g., 1 Year Official Warranty, 6 Months Store Warranty" },
        { key: "techSpecs", label: "Technical Specifications", placeholder: "e.g., Intel Core i5 10-Core, 16GB RAM, 512GB SSD, 15.6 Inch FHD", fullWidth: true },
      ];

    case CATEGORY_KEYS.FURNITURE:
      return [
        { key: "type", label: "Furniture / Appliance Type", placeholder: "e.g., L-Shaped Sectional Sofa, Refrigerator, Dining Table", required: true },
        { key: "brand", label: "Brand / Maker", placeholder: "e.g., Artisan Living ET, Beko, Kangaroo Foam" },
        { key: "material", label: "Primary Material", placeholder: "e.g., Solid Wanza Hardwood, Turkish Chenille Fabric, Stainless Steel" },
        { key: "dimensions", label: "Dimensions (L x W x H)", placeholder: "e.g., 290 cm x 210 cm x 85 cm" },
        {
          key: "condition",
          label: "Condition",
          type: "select",
          options: ["Brand New Custom Craft", "Brand New in Box", "Brand New Factory Wrapped", "Used (Excellent)"],
        },
        { key: "features", label: "Special Features", placeholder: "e.g., Stain-Resistant Fabric, ProSmart Inverter, Orthopedic Support", fullWidth: true },
      ];

    case CATEGORY_KEYS.FRUIT:
      return [
        { key: "freshness", label: "Freshness / Quality Grade", placeholder: "e.g., Grade A Farm Fresh, Certified Organic" },
        { key: "harvestDate", label: "Harvest Date / Schedule", placeholder: "e.g., Daily Morning Harvest, Nov 2026" },
        { key: "origin", label: "Farming Origin / Region", placeholder: "e.g., Chencha Highlands, Arba Minch, Holeta" },
        { key: "packaging", label: "Packaging Type", placeholder: "e.g., Ventilated Agri Crate, Eco Kraft Bag, Aerated Carton" },
        { key: "weight", label: "Net Weight", placeholder: "e.g., 15 kg, 20 kg, 1 kg" },
      ];

    default:
      return [];
  }
};
