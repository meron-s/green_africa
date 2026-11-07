import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService(ref.watch(dioProvider));
});

class PaymentService {
  final Dio _dio;

  PaymentService(this._dio);

  Future<Map<String, dynamic>> initializePayment({
    required double totalPrice,
    required String email,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String address,
    required String city,
    required String country,
    required String txRef,
    required List<Map<String, dynamic>> cart,
    String? userId,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.paymentInitialize,
        data: {
          'totalPrice': totalPrice,
          'totalPriceAfterDiscount': totalPrice,
          'currency': 'ETB',
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'phone_number': phoneNumber,
          'address': address,
          'city': city,
          'country': country,
          'tx_ref': txRef,
          'cart': cart,
          'userId': userId,
        },
      );
      
      if (response.data != null && response.data['payment_url'] != null) {
        final paymentUrl = response.data['payment_url'] as String;
        
        return {
          'payment_url': paymentUrl,
          'order_id': response.data['order_id'] as String?,
          'tx_ref': response.data['tx_ref'] as String?,
          'status': 'success',
        };
      } else {
        throw Exception('Invalid payment response: ${response.data}');
      }
    } on DioException catch (e) {
      throw Exception('Payment initialization failed: ${e.response?.data?['message'] ?? e.message}');
    } catch (e) {
      throw Exception('Payment initialization failed: $e');
    }
  }

  Future<bool> verifyPayment(String txRef) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.paymentVerify,
        queryParameters: {'tx_ref': txRef},
      );
      
      return response.data['success'] == true;
    } on DioException {
      return false;
    } catch (e) {
      return false;
    }
  }
}
