import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'models/product_model.dart';
import 'models/promotion_model.dart';
import 'models/blog_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(dioProvider));
});

class HomeRepository {
  final Dio _dio;
  static const String _productsCache = 'cached_products';
  static const String _blogsCache = 'cached_blogs';
  static const String _promotionsCache = 'cached_promotions';

  static List<Product>? _memoryProducts;
  static List<BlogModel>? _memoryBlogs;
  static List<Promotion>? _memoryPromotions;

  HomeRepository(this._dio);

  List<dynamic> _extractList(dynamic raw) {
    if (raw is String) {
      if (raw.toLowerCase().contains('<!doctype html') || raw.toLowerCase().contains('<html')) {
        throw Exception('API returned an HTML security challenge (Cloudflare). Ensure the API allows programmatic access.');
      }
      try {
        raw = jsonDecode(raw);
      } catch (_) {}
    }
    if (raw is List) return raw;
    if (raw is Map) {
      if (raw['data'] is List) return raw['data'] as List<dynamic>;
      for (var value in raw.values) {
        if (value is List) return value;
      }
    }
    return [];
  }

  Future<void> _cacheProducts(List<Product> products) async {
    _memoryProducts = products;
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(products.map((p) => p.toJson()).toList());
      await prefs.setString(_productsCache, json);
    } catch (e) {
      print('Error caching products: $e');
    }
  }

  Future<List<Product>> _getCachedProducts() async {
    if (_memoryProducts != null && _memoryProducts!.isNotEmpty) {
      return _memoryProducts!;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_productsCache);
      if (json != null) {
        final List<dynamic> decoded = jsonDecode(json);
        final list = decoded.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
        _memoryProducts = list;
        return list;
      }
    } catch (e) {
      print('Error loading cached products: $e');
    }
    return [];
  }

  Future<void> _cacheBlog(List<BlogModel> blogs) async {
    _memoryBlogs = blogs;
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(blogs.map((b) => b.toJson()).toList());
      await prefs.setString(_blogsCache, json);
    } catch (e) {
      print('Error caching blogs: $e');
    }
  }

  Future<List<BlogModel>> _getCachedBlogs() async {
    if (_memoryBlogs != null && _memoryBlogs!.isNotEmpty) {
      return _memoryBlogs!;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_blogsCache);
      if (json != null) {
        final List<dynamic> decoded = jsonDecode(json);
        final list = decoded.map((item) => BlogModel.fromJson(item as Map<String, dynamic>)).toList();
        _memoryBlogs = list;
        return list;
      }
    } catch (e) {
      print('Error loading cached blogs: $e');
    }
    return [];
  }

  Future<List<Product>> fetchProducts({bool forceRefresh = false}) async {
    if (forceRefresh) {
      _memoryProducts = null;
      return await _fetchProductsFromNetwork();
    }

    try {
      final fresh = await _fetchProductsFromNetwork();
      if (fresh.isNotEmpty) {
        return fresh;
      }
    } catch (_) {}

    if (_memoryProducts != null && _memoryProducts!.isNotEmpty) {
      return _memoryProducts!;
    }

    final cached = await _getCachedProducts();
    if (cached.isNotEmpty) {
      return cached;
    }

    return await _fetchProductsFromNetwork();
  }

  Future<List<Product>> _fetchProductsFromNetwork() async {
    try {
      final response = await _dio.get(ApiEndpoints.products);
      final list = _extractList(response.data);
      
      if (list.isEmpty) {
        return await _fetchAllProducts();
      }
      
      final products = list.map((json) => Product.fromJson(json)).toList();
      
      // Cache the products
      await _cacheProducts(products);
      
      return products;
    } on DioException catch (e) {
      final cached = await _getCachedProducts();
      if (cached.isNotEmpty) {
        return cached;
      }
      throw _handleError(e);
    } catch (e) {
      final cached = await _getCachedProducts();
      if (cached.isNotEmpty) {
        return cached;
      }
      rethrow;
    }
  }

  Future<List<Product>> _fetchAllProducts() async {
    try {
      final response = await _dio.get(ApiEndpoints.recentProducts);
      final list = _extractList(response.data);
      if (list.isEmpty) {
        return [];
      }
      final products = list.map((json) => Product.fromJson(json)).toList();
      
      await _cacheProducts(products);
      
      return products;
    } catch (e) {
      final cached = await _getCachedProducts();
      if (cached.isNotEmpty) {
        return cached;
      }
      return [];
    }
  }

  Future<Product> fetchProduct(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.product(id));
      return Product.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Promotion>> fetchPromotions() async {
    try {
      final response = await _dio.get(ApiEndpoints.promotions);
      final list = _extractList(response.data);
      final promotions = list
          .map((json) => Promotion.fromJson(json))
          .where((p) => p.active && !p.isExpired)
          .toList();
      return promotions;
    } catch (_) {
      return [];
    }
  }

  Future<List<BlogModel>> fetchBlogs({bool forceRefresh = false}) async {
    if (forceRefresh) {
      _memoryBlogs = null;
      return await _fetchBlogsFromNetwork();
    }

    try {
      final fresh = await _fetchBlogsFromNetwork();
      if (fresh.isNotEmpty) {
        return fresh;
      }
    } catch (_) {}

    if (_memoryBlogs != null && _memoryBlogs!.isNotEmpty) {
      return _memoryBlogs!;
    }

    final cached = await _getCachedBlogs();
    if (cached.isNotEmpty) {
      return cached;
    }

    return await _fetchBlogsFromNetwork();
  }

  Future<List<BlogModel>> _fetchBlogsFromNetwork() async {
    try {
      final response = await _dio.get(ApiEndpoints.blogs);
      final list = _extractList(response.data);
      final blogs = list.map((json) => BlogModel.fromJson(json)).toList();
      
      await _cacheBlog(blogs);
      return blogs;
    } catch (e) {
      final cached = await _getCachedBlogs();
      if (cached.isNotEmpty) {
        return cached;
      }
      return [];
    }
  }

  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout.';
      case DioExceptionType.receiveTimeout:
        return 'Server is taking too long to respond.';
      case DioExceptionType.badResponse:
        final msg = e.response?.data?['message'] ?? 'Unknown error';
        return 'Error ${e.response?.statusCode}: $msg';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
