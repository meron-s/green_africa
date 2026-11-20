import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import '../models/search_models.dart';

final searchApiServiceProvider = Provider<SearchApiService>((ref) {
  return SearchApiService(ref.watch(dioProvider));
});

class SearchApiService {
  final Dio _dio;
  static const String _recentSearchesKey = 'recent_search_history_v2';
  static const List<String> defaultPopularSearches = [
    'Toyota',
    'Samsung Galaxy',
    'Fresh Mango',
    '3 Bedroom Apartment',
    'iPhone 15',
    'Living Room Sofa',
    'Fresh Sweet Peaches',
    'Sony Wireless',
  ];

  SearchApiService(this._dio);

  Future<SearchResultPage> search({
    String query = '',
    SearchFilterState filters = const SearchFilterState(),
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = filters.toQueryParams();
    if (query.trim().isNotEmpty) {
      queryParams['q'] = query.trim();
    }
    queryParams['page'] = page;
    queryParams['limit'] = limit;

    // 1. Try specialized search endpoint
    try {
      final response = await _dio.get(
        ApiEndpoints.search,
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data is Map<String, dynamic> && (data['success'] == true || data.containsKey('products'))) {
        final rawProducts = data['products'] as List<dynamic>? ?? [];
        final products = rawProducts
            .whereType<Map<String, dynamic>>()
            .map((item) => Product.fromJson(item))
            .toList();

        final total = data['total'] is num ? (data['total'] as num).toInt() : products.length;
        final totalPages = data['totalPages'] is num ? (data['totalPages'] as num).toInt() : 1;
        final hasMore = data['hasMore'] is bool ? (data['hasMore'] as bool) : (page < totalPages);

        return SearchResultPage(
          products: products,
          total: total,
          page: page,
          limit: limit,
          totalPages: totalPages,
          hasMore: hasMore,
        );
      }
    } catch (e) {
      debugPrint('Search endpoint failed, attempting fallback query to products: $e');
    }

    // 2. Fallback to /api/product with search query params
    try {
      final response = await _dio.get(
        ApiEndpoints.products,
        queryParameters: queryParams,
      );

      final data = response.data;
      List<dynamic> rawList = [];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data['products'] is List) {
          rawList = data['products'] as List<dynamic>;
        } else if (data['data'] is List) {
          rawList = data['data'] as List<dynamic>;
        }
      }

      if (rawList.isNotEmpty) {
        final products = rawList
            .whereType<Map<String, dynamic>>()
            .map((item) => Product.fromJson(item))
            .toList();

        return SearchResultPage(
          products: products,
          total: products.length,
          page: page,
          limit: limit,
          totalPages: 1,
          hasMore: false,
        );
      }
    } catch (fallbackError) {
      debugPrint('Fallback search query also failed: $fallbackError');
    }

    return SearchResultPage.empty();
  }

  Future<List<SearchSuggestion>> getSuggestions(String query, {int limit = 8}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    try {
      final response = await _dio.get(
        ApiEndpoints.searchSuggestions,
        queryParameters: {'q': trimmed, 'limit': limit},
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['suggestions'] is List) {
        return (data['suggestions'] as List)
            .whereType<Map<String, dynamic>>()
            .map((s) => SearchSuggestion.fromJson(s))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('SearchApiService.getSuggestions error: $e');
      return [];
    }
  }

  Future<SearchFilterOptions> getFilterOptions({String? category}) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (category != null && category.isNotEmpty && category != 'All') {
        queryParams['category'] = category;
      }

      final response = await _dio.get(
        ApiEndpoints.searchFilters,
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['filters'] is Map<String, dynamic>) {
        return SearchFilterOptions.fromJson(data['filters'] as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('SearchApiService.getFilterOptions fallback: $e');
    }

    return const SearchFilterOptions(
      categories: [
        'Vehicles',
        'Property',
        'Phones & Tablets',
        'Electronics',
        'Home, Furniture & Appliances',
        'Fruits',
      ],
      brands: [
        'Toyota',
        'Apple',
        'Samsung',
        'Sony',
        'Hisense',
        'Oraimo',
        'Anker',
        'Habesha Craft',
      ],
      locations: [
        'Addis Ababa',
        'Bole',
        'Kazanchis',
        'Ayat',
        'CMC',
        'Arba Minch',
      ],
      minPrice: 0,
      maxPrice: 10000000,
      conditions: [
        'Brand New',
        'Brand New Sealed',
        'Used (Like New)',
        'Foreign Used (Clean)',
        'Refurbished',
      ],
    );
  }

  // --- Search History ---
  Future<List<String>> getRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_recentSearchesKey) ?? [];
    } catch (e) {
      debugPrint('getRecentSearches error: $e');
      return [];
    }
  }

  Future<void> saveRecentSearch(String term) async {
    final clean = term.trim();
    if (clean.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> list = prefs.getStringList(_recentSearchesKey) ?? [];
      list.removeWhere((item) => item.toLowerCase() == clean.toLowerCase());
      list.insert(0, clean);
      if (list.length > 12) {
        list = list.sublist(0, 12);
      }
      await prefs.setStringList(_recentSearchesKey, list);
    } catch (e) {
      debugPrint('saveRecentSearch error: $e');
    }
  }

  Future<void> removeRecentSearch(String term) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> list = prefs.getStringList(_recentSearchesKey) ?? [];
      list.removeWhere((item) => item.toLowerCase() == term.toLowerCase());
      await prefs.setStringList(_recentSearchesKey, list);
    } catch (e) {
      debugPrint('removeRecentSearch error: $e');
    }
  }

  Future<void> clearRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentSearchesKey);
    } catch (e) {
      debugPrint('clearRecentSearches error: $e');
    }
  }
}
