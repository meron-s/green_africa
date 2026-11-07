import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'models/order_model.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(dioProvider));
});

class ProfileRepository {
  final Dio _dio;

  ProfileRepository(this._dio);

  Future<List<OrderModel>> fetchMyOrders() async {
    final response = await _dio.get(ApiEndpoints.myOrders);
    final data = response.data as Map<String, dynamic>;
    final orders = data['orders'] as List<dynamic>? ?? [];
    return orders.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveAddress(String address) async {
    await _dio.put(ApiEndpoints.saveAddress, data: {'address': address});
  }
}
