import 'package:dio/dio.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/auth/data/models/user_model.dart';

class AuthApiService {
  final Dio _dio;

  AuthApiService(this._dio);

  Future<User> login({required String email, required String password, String? role}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
          if (role != null) 'role': role,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final user = User.fromJson(data);
      await TokenService.saveUserData(
        id: user.id,
        firstname: user.firstname,
        lastname: user.lastname,
        email: user.email,
        mobile: user.mobile,
        role: user.role,
        token: user.token,
      );
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> loginWithGoogle({
    String? idToken,
    String? accessToken,
    String? email,
    String? firstname,
    String? lastname,
    String? photoUrl,
    String? role,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.googleLogin,
        data: {
          if (idToken != null) 'idToken': idToken,
          if (accessToken != null) 'accessToken': accessToken,
          if (email != null) 'email': email,
          if (firstname != null) 'firstname': firstname,
          if (lastname != null) 'lastname': lastname,
          if (photoUrl != null) 'profilePicture': photoUrl,
          if (role != null) 'role': role,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final user = User.fromJson(data);
      await TokenService.saveUserData(
        id: user.id,
        firstname: user.firstname,
        lastname: user.lastname,
        email: user.email,
        mobile: user.mobile,
        role: user.role,
        token: user.token,
      );
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
    required String mobile,
    String role = 'user',
    String? storeName,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.register,
        data: {
          'firstname': firstname,
          'lastname': lastname,
          'email': email,
          'password': password,
          'mobile': mobile,
          'role': role,
          if (storeName != null) 'storeName': storeName,
        },
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> verifyEmail({required String email, required String otp}) async {
    try {
      await _dio.post(
        ApiEndpoints.verifyEmail,
        data: {'email': email, 'otp': otp},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> forgotPassword({required String email, String? role}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.forgotPassword,
        data: {
          'email': email,
          if (role != null) 'role': role,
        },
      );
      if (response.statusCode != null && response.statusCode! >= 400) {
        final message = (response.data is Map ? response.data['message'] : null) ?? 'Failed to send reset code';
        throw Exception(message);
      }
      return (response.data is Map) ? Map<String, dynamic>.from(response.data as Map) : {};
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> verifyOtp({required String email, required String otp}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: {'email': email, 'otp': otp},
      );
      if (response.statusCode != null && response.statusCode! >= 400) {
        final message = (response.data is Map ? response.data['message'] : null) ?? 'Invalid or expired verification code';
        throw Exception(message);
      }
      final data = (response.data is Map) ? response.data as Map : {};
      return data['resetToken']?.toString() ?? '';
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? otp,
    String? resetToken,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.resetPassword,
        data: {
          'email': email,
          'newPassword': newPassword,
          if (otp != null) 'otp': otp,
          if (resetToken != null) 'resetToken': resetToken,
        },
      );
      if (response.statusCode != null && response.statusCode! >= 400) {
        final message = (response.data is Map ? response.data['message'] : null) ?? 'Failed to reset password';
        throw Exception(message);
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> requestPinChangeOtp() async {
    try {
      final response = await _dio.post(ApiEndpoints.requestPinChangeOtp);
      if (response.statusCode != null && response.statusCode! >= 400) {
        final message = (response.data is Map ? response.data['message'] : null) ?? 'Failed to send PIN change OTP';
        throw Exception(message);
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> changePin({
    required String newPin,
    String? otp,
    String? oldPin,
  }) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.changePin,
        data: {
          'newPin': newPin,
          if (otp != null) 'otp': otp,
          if (oldPin != null) 'oldPin': oldPin,
        },
      );
      if (response.statusCode != null && response.statusCode! >= 400) {
        final message = (response.data is Map ? response.data['message'] : null) ?? 'Failed to change PIN';
        throw Exception(message);
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    await TokenService.clear();
  }

  String _handleError(DioException e) {
    if (e.response?.data != null && e.response?.data is Map) {
      return e.response?.data['message']?.toString() ?? 'Authentication failed';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your internet.';
    }
    return 'Check your connection and try again.';
  }
}
