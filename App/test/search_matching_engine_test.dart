import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/search/data/models/search_models.dart';
import 'package:ecommerce_app_1/features/search/domain/services/search_matching_engine.dart';

void main() {
  group('SearchMatchingEngine Tests', () {
    final List<Product> sampleProducts = [
      Product(
        id: '1',
        name: 'Verification Toyota Land Cruiser Prado 2023',
        description: 'Direct verification test for category-aware vehicles with powerful turbo diesel engine.',
        price: 9200000,
        oldPrice: 9500000,
        image: 'https://example.com/toyota.jpg',
        category: 'Vehicles',
        subcategory: 'Cars & SUVs',
        stockCount: 2,
        attributes: {
          'brand': 'Toyota',
          'model': 'Land Cruiser Prado',
          'year': '2023',
          'engine': '2.8L Turbo Diesel',
          'location': 'Addis Ababa',
          'condition': 'Foreign Used Like New',
          'transmission': 'Automatic',
        },
        createdAt: DateTime.parse('2026-11-18T19:33:03.377Z'),
      ),
      Product(
        id: '2',
        name: 'Finished 3 Bedroom Apartment in Ayat',
        description: 'Modern luxury 3 bedroom apartment located in Ayat with elevator, generator, and parking.',
        price: 9500000,
        oldPrice: 10200000,
        image: 'https://example.com/apartment.jpg',
        category: 'Property',
        subcategory: 'Apartments & Condos',
        stockCount: 1,
        attributes: {
          'brand': 'Ayat Real Estate',
          'propertyType': 'Apartment',
          'bedrooms': '3',
          'bathrooms': '2',
          'area': '145 m²',
          'location': 'Ayat, Addis Ababa',
          'condition': 'Brand New',
        },
        createdAt: DateTime.parse('2026-10-28T20:24:13.296Z'),
      ),
      Product(
        id: '3',
        name: 'Apple iPhone 15 Pro Max 256GB',
        description: 'Natural Titanium with A17 Pro chip and 5x optical telephoto camera.',
        price: 165000,
        oldPrice: 178000,
        image: 'https://example.com/iphone.jpg',
        category: 'Phones & Tablets',
        subcategory: 'Mobile Phones',
        stockCount: 14,
        attributes: {
          'brand': 'Apple',
          'model': 'iPhone 15 Pro Max',
          'storage': '256GB',
          'ram': '8GB',
          'condition': 'Brand New Sealed',
          'batteryHealth': '100%',
        },
        createdAt: DateTime.parse('2026-10-28T20:24:13.296Z'),
      ),
      Product(
        id: '4',
        name: 'Sony Alpha A7 IV Mirrorless Camera',
        description: '33MP Full-Frame Exmor R CMOS Sensor, 4K 60p 10-bit video camera.',
        price: 185000,
        oldPrice: 198000,
        image: 'https://example.com/sony.jpg',
        category: 'Electronics',
        subcategory: 'Cameras & Optics',
        stockCount: 5,
        attributes: {
          'brand': 'Sony',
          'model': 'Alpha A7 IV',
          'condition': 'Brand New Sealed',
          'warranty': '2 Years Official Warranty',
          'techSpecs': '33MP Full-Frame, 4K 60p',
        },
        createdAt: DateTime.parse('2026-10-28T20:24:13.296Z'),
      ),
      Product(
        id: '5',
        name: 'Modern Leather Sectional Sofa',
        description: 'Premium living room sectional sofa handcrafted with genuine leather.',
        price: 78000,
        oldPrice: 85000,
        image: 'https://example.com/sofa.jpg',
        category: 'Home, Furniture & Appliances',
        subcategory: 'Living Room Furniture',
        stockCount: 3,
        attributes: {
          'brand': 'Habesha Craft',
          'type': 'Sectional Sofa',
          'material': 'Genuine Italian Leather',
          'dimensions': '280cm x 170cm x 85cm',
          'condition': 'Brand New',
        },
        createdAt: DateTime.parse('2026-10-28T20:24:13.296Z'),
      ),
      Product(
        id: '6',
        name: 'Sweet Fresh Cavendish Bananas 30kg Crate',
        description: 'Naturally ripened Cavendish sweet bananas packed in 30kg wholesale crates.',
        price: 2100,
        oldPrice: 2400,
        image: 'https://example.com/bananas.jpg',
        category: 'Fruits',
        subcategory: 'Tropical & Exotic Fruits',
        stockCount: 250,
        attributes: {
          'brand': 'Fresh Produce',
          'freshness': 'Grade A Farm Fresh',
          'origin': 'Arba Minch, Gamo Zone',
          'weight': '30 kg',
          'packaging': 'Ventilated Agri Crate',
        },
        createdAt: DateTime.parse('2026-10-28T20:24:13.296Z'),
      ),
    ];

    test('1. Partial word search across all 6 categories', () {
      // Vehicles: "toyo"
      final rVehicles = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'toyo');
      expect(rVehicles.any((p) => p.category == 'Vehicles'), isTrue);

      // Property: "apart"
      final rProperty = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'apart');
      expect(rProperty.any((p) => p.category == 'Property'), isTrue);

      // Phones: "iph"
      final rPhones = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'iph');
      expect(rPhones.any((p) => p.category == 'Phones & Tablets'), isTrue);

      // Electronics: "son"
      final rElectronics = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'son');
      expect(rElectronics.any((p) => p.category == 'Electronics'), isTrue);

      // Furniture: "sof"
      final rFurniture = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'sof');
      expect(rFurniture.any((p) => p.category == 'Home, Furniture & Appliances'), isTrue);

      // Fruits: "banan"
      final rFruits = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'banan');
      expect(rFruits.any((p) => p.category == 'Fruits'), isTrue);
    });

    test('2. Word order independence (e.g. "prado toyota" matches "Toyota Land Cruiser Prado")', () {
      final results = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'prado toyota');
      expect(results.isNotEmpty, isTrue);
      expect(results.first.title.contains('Prado'), isTrue);
    });

    test('3. Typo tolerance and fuzzy matching', () {
      // "Toyoda" -> Toyota
      final r1 = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'Toyoda');
      expect(r1.isNotEmpty, isTrue);
      expect(r1.first.brand, equals('Toyota'));

      // "Iphon" -> iPhone
      final r2 = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'Iphon');
      expect(r2.isNotEmpty, isTrue);
      expect(r2.first.title.contains('iPhone'), isTrue);

      // "aprtment" -> Apartment
      final r3 = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'aprtment');
      expect(r3.isNotEmpty, isTrue);
      expect(r3.first.category, equals('Property'));
    });

    test('4. Searching specifications & attributes', () {
      // Search by vehicle engine spec: "Turbo Diesel"
      final rEngine = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'Turbo Diesel');
      expect(rEngine.isNotEmpty, isTrue);
      expect(rEngine.first.category, equals('Vehicles'));

      // Search by phone storage: "256GB"
      final rStorage = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: '256GB');
      expect(rStorage.isNotEmpty, isTrue);
      expect(rStorage.first.category, equals('Phones & Tablets'));

      // Search by furniture material: "Italian Leather"
      final rMaterial = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'Italian Leather');
      expect(rMaterial.isNotEmpty, isTrue);
      expect(rMaterial.first.category, equals('Home, Furniture & Appliances'));

      // Search by fruit origin: "Arba Minch"
      final rOrigin = SearchMatchingEngine.filterAndSort(products: sampleProducts, query: 'Arba Minch');
      expect(rOrigin.isNotEmpty, isTrue);
      expect(rOrigin.first.category, equals('Fruits'));
    });

    test('5. Filtering by category and price range', () {
      final filtered = SearchMatchingEngine.filterAndSort(
        products: sampleProducts,
        query: '',
        filters: const SearchFilterState(
          category: 'Phones & Tablets',
          minPrice: 100000,
          maxPrice: 200000,
        ),
      );
      expect(filtered.length, equals(1));
      expect(filtered.first.title, contains('iPhone 15 Pro Max'));
    });

    test('6. Smart suggestions generation', () {
      final suggestions = SearchMatchingEngine.generateSuggestions(sampleProducts, 'Toyo');
      expect(suggestions.isNotEmpty, isTrue);
      expect(suggestions.first.type, equals('product'));
      expect(suggestions.first.text, contains('Toyota'));
      expect(suggestions.first.price, isNotNull);
      expect(suggestions.first.category, equals('Vehicles'));
    });
  });
}
