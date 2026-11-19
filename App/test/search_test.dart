import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app_1/features/search/data/models/search_models.dart';

void main() {
  group('Search Models Tests', () {
    test('SearchFilterState activeFilterCount calculates accurately', () {
      const emptyFilters = SearchFilterState();
      expect(emptyFilters.activeFilterCount, 0);

      final withCategory = emptyFilters.copyWith(category: 'Vehicles');
      expect(withCategory.activeFilterCount, 1);

      final withPrice = withCategory.copyWith(minPrice: 1000, maxPrice: 50000);
      expect(withPrice.activeFilterCount, 3);

      final withStock = withPrice.copyWith(inStock: true);
      expect(withStock.activeFilterCount, 4);

      final withBrand = withStock.copyWith(brand: 'Toyota');
      expect(withBrand.activeFilterCount, 5);

      final queryParams = withBrand.toQueryParams();
      expect(queryParams['category'], 'Vehicles');
      expect(queryParams['minPrice'], 1000.0);
      expect(queryParams['maxPrice'], 50000.0);
      expect(queryParams['inStock'], 'true');
      expect(queryParams['brand'], 'Toyota');
      expect(queryParams['sort'], 'relevance');
    });

    test('SearchSuggestion.fromJson parses correctly', () {
      final json = {
        'type': 'product',
        'id': 'abc-123',
        'text': 'Toyota RAV4 2022',
        'category': 'Vehicles',
        'brand': 'Toyota',
        'price': 8800000,
        'image': 'https://example.com/car.jpg',
      };

      final suggestion = SearchSuggestion.fromJson(json);
      expect(suggestion.type, 'product');
      expect(suggestion.id, 'abc-123');
      expect(suggestion.text, 'Toyota RAV4 2022');
      expect(suggestion.category, 'Vehicles');
      expect(suggestion.brand, 'Toyota');
      expect(suggestion.price, 8800000.0);
      expect(suggestion.image, 'https://example.com/car.jpg');
    });

    test('SearchFilterOptions.fromJson parses options and price bounds', () {
      final json = {
        'categories': ['Vehicles', 'Fruits'],
        'brands': ['Toyota', 'Fresh Farms'],
        'locations': ['Addis Ababa'],
        'conditions': ['Brand New', 'Used'],
        'minPrice': 50,
        'maxPrice': 200000,
      };

      final options = SearchFilterOptions.fromJson(json);
      expect(options.categories.length, 2);
      expect(options.brands, contains('Toyota'));
      expect(options.locations, contains('Addis Ababa'));
      expect(options.minPrice, 50.0);
      expect(options.maxPrice, 200000.0);
    });
  });
}
