import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';

final wishlistApiServiceProvider = Provider<WishlistApiService>((ref) {
  return WishlistApiService(ref.watch(dioProvider));
});

class WishlistApiService {
  final Dio _dio;

  WishlistApiService(this._dio);

  List<dynamic> _extractList(dynamic raw) {
    if (raw is String) {
      try { raw = jsonDecode(raw); } catch (_) {}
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

  Future<List<Product>> getWishlist() async {
    try {
      final token = await TokenService.getToken();
      final response = await _dio.get(
        ApiEndpoints.wishlist,
        options: Options(
          headers: {
            'Authorization': token != null ? 'Bearer $token' : '',
          },
        ),
      );
      final list = _extractList(response.data);
      return list.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addToWishlist(String productId) async {
    try {
      final token = await TokenService.getToken();
      await _dio.post(
        ApiEndpoints.wishlistAdd,
        data: {'productId': productId},
        options: Options(
          headers: {
            'Authorization': token != null ? 'Bearer $token' : '',
          },
        ),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    try {
      final token = await TokenService.getToken();
      await _dio.delete(
        ApiEndpoints.wishlistRemove(productId),
        options: Options(
          headers: {
            'Authorization': token != null ? 'Bearer $token' : '',
          },
        ),
      );
    } catch (e) {
      rethrow;
    }
  }
}
