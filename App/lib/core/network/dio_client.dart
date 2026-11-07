import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import '../constants/api_endpoints.dart';
import 'error_handler.dart';

class DioClient {
  DioClient._();

  static final Dio instance = _createDio();

  static Dio _createDio() {
    // Create cache options
    final cacheOptions = CacheOptions(
      store: MemCacheStore(), // In-memory cache
      policy: CachePolicy.forceCache, // Try cache first
      hitCacheOnErrorExcept: [401, 403], // Use cache on error except auth errors
      maxStale: const Duration(minutes: 10), // Allow stale data for 10 minutes
      priority: CachePriority.high,
      keyBuilder: (request) {
        // Create unique cache key
        return request.uri.toString();
      },
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.base,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        // Add cache headers
        headers: {
          'Cache-Control': 'public, max-age=300',
          'Accept': 'application/json',
        },
      ),
    );

    // Add cache interceptor
    dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));

    // Add logging and error handling interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add If-None-Match header if ETag is cached
          final etag = _getCachedETag(options.uri.toString());
          if (etag != null) {
            options.headers['If-None-Match'] = etag;
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Cache ETag for future requests
          final etag = response.headers.value('etag');
          if (etag != null) {
            _cacheETag(response.requestOptions.uri.toString(), etag);
          }
          
          // Handle 304 Not Modified
          if (response.statusCode == 304) {
            // Return cached data
            return handler.next(response);
          }
          
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          final message = ErrorHandler.getMessage(error);
          print(message);
          handler.next(error);
        },
      ),
    );

    return dio;
  }

  // Simple ETag cache storage
  static final Map<String, String> _etagCache = {};

  static String? _getCachedETag(String url) {
    return _etagCache[url];
  }

  static void _cacheETag(String url, String etag) {
    _etagCache[url] = etag;
  }

  static void clearCache() {
    _etagCache.clear();
  }
}
