import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../constants/api_endpoints.dart';
import '../services/token_service.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.base,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (!kIsWeb) 'User-Agent': 'GreenAfricaMarketplace/1.0.1',
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ),
  );

  // Handle SSL certificate issues
  if (!kIsWeb) {
    try {
      (dio.httpClientAdapter as dynamic).onHttpClientCreate = (HttpClient client) {
        client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
        return client;
      };
    } catch (e) {
      print('Warning: Could not configure SSL bypass: $e');
    }
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final token = await TokenService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            print('✅ Request with token: ${token.substring(0, 20)}...');
          } else {
            print('⚠️ No token found for request');
          }
        } catch (e) {
          print('❌ Error getting token: $e');
        }
        print('📤 REQUEST: ${options.method} ${options.path}');
        print('📤 Headers: ${options.headers}');
        if (options.data != null) {
          print('📤 Body: ${options.data}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
        print('📥 Response body: ${response.data}');
        handler.next(response);
      },
      onError: (error, handler) {
        print('❌ ERROR: ${error.response?.statusCode} - ${error.message}');
        print('❌ Error type: ${error.type}');
        print('❌ Full response body: ${error.response?.data}');
        print('❌ Request path: ${error.requestOptions.path}');
        print('❌ Request headers: ${error.requestOptions.headers}');
        
        if (error.response?.statusCode == 401) {
          print('🔐 Token expired or invalid - clearing session');
          TokenService.clear();
        }
        
        if (error.response?.statusCode == 500) {
          print('🔴 SERVER ERROR 500 - Backend is crashing');
          print('🔴 Server message: ${error.response?.data}');
        }
        
        handler.next(error);
      },
    ),
  );

  return dio;
});
