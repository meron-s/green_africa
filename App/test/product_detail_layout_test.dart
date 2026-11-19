import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';

class ProductsNotifierMock extends ProductsNotifier {
  final List<Product> _mockList;
  ProductsNotifierMock(this._mockList);

  @override
  Future<List<Product>> build() async => _mockList;
}

void main() {
  setUpAll(() {
    dotenv.loadFromString(envString: 'API_BASE_URL=http://localhost:4000\n');
  });

  group('ProductDetailScreen Long Specification Overflow Tests', () {
    final testProducts = [
      // 1. Property with long Features, Legal Details, and Location
      Product(
        id: 'test_property_long',
        name: 'Luxury 5-Bedroom Executive Villa with Swimming Pool',
        description: 'Prime executive residence located in the heart of Bole. Featuring state-of-the-art architecture, luxury finishes, expansive private gardens, and high-security perimeter.',
        price: 85000000,
        oldPrice: 95000000,
        image: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c',
        category: 'Property',
        subcategory: 'Houses & Villas',
        unit: 'property',
        isAvailable: true,
        stockCount: 1,
        attributes: {
          'propertyType': 'Luxury Villa & Compound',
          'location': 'Addis Ababa, Bole Sub-City, Woreda 03, Around Edna Mall, Next to Atlas Hotel, House No. 452',
          'features': 'Olympic Size Swimming Pool, 24/7 Backup Generator, Modern Fitness Gym, Rooftop Terrace, Underground Parking with 4 Spaces, High-Speed Elevators, 24-Hour Security & CCTV System',
          'ownership': 'Clean Title Deed / Digital Certificate of Ownership, Free of Any Encumbrance or Bank Collateral, Municipal Tax Cleared for Year 2026, Ready for Immediate Transfer at Land Registry Office',
          'area': '500 sq.m',
          'bedrooms': '5',
          'bathrooms': '6',
        },
      ),

      // 2. Vehicle with long Specifications, Features, and Legal Details
      Product(
        id: 'test_vehicle_long',
        name: '2024 Toyota Land Cruiser 300 VXR Twin Turbo Diesel',
        description: 'Flagship SUV in immaculate showroom condition with full manufacturer documentation, premium off-road package, and luxury interior amenities.',
        price: 28000000,
        oldPrice: 31000000,
        image: 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf',
        category: 'Vehicles',
        subcategory: 'Cars & SUVs',
        unit: 'vehicle',
        isAvailable: true,
        stockCount: 2,
        attributes: {
          'brand': 'Toyota',
          'model': 'Land Cruiser 300 VXR',
          'year': '2024',
          'mileage': '4,500 km',
          'fuelType': 'Diesel',
          'transmission': '10-Speed Automatic',
          'engine': '3.3L Twin-Turbo V6 (304 HP / 700 Nm)',
          'condition': 'Brand New Showroom Condition',
          'location': 'Bole Atlas Area, Beside Edna Mall, Addis Ababa, Ethiopia',
          'specs': '3.3L V6 Twin-Turbo Diesel Engine, 10-Speed Direct-Shift Automatic, Full-Time 4WD with Multi-Terrain Select, Adaptive Variable Suspension (AVS), Crawl Control, Dual-Tank 110L Fuel Capacity',
          'features': '12.3-inch Touchscreen Navigation, 14-Speaker JBL Premium Sound System, Wireless Apple CarPlay & Android Auto, Ventilated Leather Seats, Panoramic Moonroof, Blind Spot Monitor with 360-degree Panoramic View',
          'legalDetails': 'Original Import Customs Cleared, Duty Paid with Original Bill of Lading, Libre in Seller Name, No Previous Accidents, Single Expat Owner',
          'warranty': '3 Years or 100,000 km Full Manufacturer Warranty with Free Scheduled Maintenance',
        },
      ),

      // 3. Electronics with long Specifications, Warranty, and Continuous String
      Product(
        id: 'test_electronics_long',
        name: 'Apple MacBook Pro 16-inch M3 Max (128GB RAM, 2TB SSD)',
        description: 'The most powerful pro laptop for creators and developers, equipped with top-tier silicon and revolutionary battery endurance.',
        price: 490000,
        oldPrice: 530000,
        image: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8',
        category: 'Electronics',
        subcategory: 'Laptops & Computers',
        unit: 'item',
        isAvailable: true,
        stockCount: 5,
        attributes: {
          'brand': 'Apple',
          'model': 'MacBook Pro 16-inch Space Black',
          'condition': 'Brand New Sealed in Box',
          'specs': 'Apple M3 Max Chip (16-core CPU, 40-core GPU, 16-core Neural Engine), 128GB Unified Memory, 2TB PCIe 4.0 SSD, 16.2-inch Liquid Retina XDR Display (3456x2234 at 254 ppi, 120Hz ProMotion), 140W USB-C Power Adapter',
          'warranty': '2 Years AppleCare+ Worldwide Protection with Unlimited Accidental Damage Incidents Coverage',
          'features': 'MagSafe 3 Fast Charging, 3 Thunderbolt 4 USB-C Ports, HDMI 2.1 8K Output, SDXC UHS-II Card Slot, Six-Speaker Studio Sound System with Force-Cancelling Woofers',
        },
      ),

      // 4. Furniture with long Dimensions, Material, and Features
      Product(
        id: 'test_furniture_long',
        name: 'Custom Nordic Modular Sectional Sofa with Storage Chaise',
        description: 'Handcrafted luxury living room sofa designed for maximum ergonomic relaxation and contemporary aesthetic appeal.',
        price: 185000,
        oldPrice: 210000,
        image: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc',
        category: 'Furniture',
        subcategory: 'Living Room',
        unit: 'set',
        isAvailable: true,
        stockCount: 3,
        attributes: {
          'type': 'L-Shaped Modular Reversible Sectional',
          'brand': 'Nordic Living Copenhagen',
          'material': 'Solid Kiln-Dried Teak Hardwood Frame with High-Resilience 45D Memory Foam and Stain-Resistant Breathable Organic Linen Fabric',
          'dimensions': '320cm Total Width x 185cm Chaise Depth x 88cm Backrest Height x 45cm Ergonomic Seat Height',
          'condition': 'Brand New Custom Made',
          'features': 'Concealed Hydraulic Storage Ottoman, Reversible Left/Right Chaise, Removable Machine-Washable Covers, Built-in USB-A and USB-C Charging Hub in Armrest',
          'location': 'Sarbet Furniture Showroom, Old Airport District, Addis Ababa',
        },
      ),

      // 5. Produce/Fruit with long Storage Instructions and Freshness details
      Product(
        id: 'test_fruit_long',
        name: 'Organic Highland Strawberries (Premium Export Grade)',
        description: 'Freshly harvested highland strawberries grown sustainably without synthetic pesticides or chemicals in rich volcanic soil.',
        price: 850,
        oldPrice: 1000,
        image: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6',
        category: 'Fruits',
        subcategory: 'Berries',
        unit: 'kg',
        isAvailable: true,
        stockCount: 50,
        attributes: {
          'freshness': 'Picked Fresh at Sunrise Today (100% Certified Organic Highland Crop)',
          'harvestDate': 'November 19, 2026',
          'origin': 'Green Africa Farm Estate, Mount Wenchi Volcanic Crater Highlands, Oromia, Ethiopia',
          'packaging': 'Food-Grade Ventilated Biodegradable Kraft Punnets with Shock-Absorbent Cushions',
          'weight': '1.0 kg per carton pack',
          'storageInstructions': 'Keep refrigerated between 2°C and 5°C. Do not wash until immediately prior to consumption. Retains optimal peak crispness for 7 days.',
        },
      ),
    ];

    final viewports = [
      const Size(320, 640),   // Ultra-narrow Android
      const Size(360, 800),   // Compact Android
      const Size(393, 852),   // Standard Android
      const Size(472, 1024),  // Screenshot test resolution
    ];

    for (final product in testProducts) {
      for (final size in viewports) {
        testWidgets('${product.category} at ${size.width}x${size.height} renders long specs without overflow', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          tester.view.padding = const FakeViewPadding(top: 36, bottom: 20);

          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
            tester.view.resetPadding();
          });

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                productsProvider.overrideWith(() => ProductsNotifierMock([product])),
              ],
              child: MaterialApp(
                home: ProductDetailScreen(
                  product: product,
                  heroTag: 'test_${product.id}',
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // 1. Verify Image starts at top y=0
          final pageView = find.byType(PageView);
          expect(pageView, findsOneWidget);
          expect(tester.getTopLeft(pageView).dy, equals(0.0));

          // 2. Verify Product Title is rendered
          expect(find.text(product.name), findsOneWidget);

          // 3. Verify Contact Seller bottom bar is present
          expect(find.text('Contact Seller'), findsOneWidget);

          // 4. CRITICAL: Verify NO RenderFlex horizontal overflow or exception occurred!
          final exception = tester.takeException();
          expect(exception, isNull, reason: 'Must render with 0 exceptions and 0 overflows at ${size.width}x${size.height}');
        });
      }
    }
  });
}
