import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import '../models/category_model.dart';

final categoryApiServiceProvider = Provider<CategoryApiService>((ref) {
  return CategoryApiService(ref.watch(dioProvider));
});

class CategoryApiService {
  final Dio _dio;

  CategoryApiService(this._dio);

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

  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _dio.get('${ApiEndpoints.categories}/');
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Categories request failed (${response.statusCode})',
      );
    }
    final list = _extractList(response.data);
    final categories = <CategoryModel>[];
    for (final item in list) {
      if (item is! Map) continue;
      try {
        categories.add(
          CategoryModel.fromJson(Map<String, dynamic>.from(item)),
        );
      } catch (_) {
        // Skip malformed rows; keep the rest of the catalog.
      }
    }
    return categories;
  }

  Future<List<SubcategoryModel>> fetchSubcategories() async {
    final response = await _dio.get('${ApiEndpoints.subcategories}/');
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Subcategories request failed (${response.statusCode})',
      );
    }
    final list = _extractList(response.data);
    final subs = <SubcategoryModel>[];
    for (final item in list) {
      if (item is! Map) continue;
      try {
        subs.add(
          SubcategoryModel.fromJson(Map<String, dynamic>.from(item)),
        );
      } catch (_) {
        // Skip malformed rows; keep the rest of the catalog.
      }
    }
    return subs;
  }
}
