import 'package:dio/dio.dart';

class ErrorHandler {
  ErrorHandler._();

  static String getMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Connection timed out. Please try again.';
    }

    if (error.type == DioExceptionType.badResponse) {
      final statusCode = error.response?.statusCode;
      switch (statusCode) {
        case 400:
          return 'Bad request. Please check your input.';
        case 401:
          return 'Authentication failed. Please log in again.';
        case 404:
          return 'Requested resource was not found.';
        case 500:
          return 'Server error. Please try again later.';
        default:
          return 'Unexpected server response ($statusCode).';
      }
    }

    if (error.type == DioExceptionType.cancel) {
      return 'Request canceled.';
    }

    return 'Something went wrong. Please try again.';
  }
}
