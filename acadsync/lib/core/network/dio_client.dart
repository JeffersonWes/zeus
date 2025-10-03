import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../services/storage_service.dart';

class DioClient {
  static Dio? _dio;

  static Dio get instance {
    _dio ??= _createDio();
    return _dio!;
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: AppConstants.connectionTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      sendTimeout: AppConstants.connectionTimeout,
      headers: {
        ApiConstants.contentType: ApiConstants.applicationJson,
      },
    ));

    // Add interceptors
    dio.interceptors.addAll([
      AuthInterceptor(),
      ResponseNormalizerInterceptor(),
      if (kDebugMode) LoggingInterceptor(),
      RetryInterceptor(),
    ]);

    return dio;
  }

  static void updateBaseUrl(String baseUrl) {
    _dio?.options.baseUrl = baseUrl;
  }

  static void dispose() {
    _dio?.close();
    _dio = null;
  }
}

// Response Normalizer Interceptor - Handles List responses for Retrofit
class ResponseNormalizerInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;

    if (data is String) {
      final trimmed = data.trim();

      if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
          (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
        try {
          response.data = jsonDecode(trimmed);
        } catch (_) {
          // Ignore parse failures and leave as-is
        }
      }
    }

    if (data is List) {
      final isListOfMaps = data.isEmpty || data.first is Map;

      if (isListOfMaps) {
        response.data = {
          'success': true,
          'data': data,
        };
      }
    }

    handler.next(response);
  }
}

// Authentication Interceptor
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip auth for login, register, and refresh endpoints
    final skipAuth = [
      ApiConstants.login,
      ApiConstants.register,
      ApiConstants.refresh,
    ].any((endpoint) => options.path.contains(endpoint));

    if (!skipAuth) {
      final accessToken = await StorageService.getAccessToken();
      if (accessToken != null) {
        options.headers[ApiConstants.authHeader] = 'Bearer $accessToken';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 unauthorized errors
    if (err.response?.statusCode == 401) {
      final refreshToken = await StorageService.getRefreshToken();
      
      if (refreshToken != null && !err.requestOptions.path.contains(ApiConstants.refresh)) {
        try {
          // Attempt to refresh token
          final response = await _refreshToken(refreshToken);
          
          if (response != null) {
            // Save new tokens
            await StorageService.saveTokens(
              accessToken: response['accessToken'],
              refreshToken: response['refreshToken'] ?? refreshToken,
            );
            
            // Retry the original request with new token
            final retryOptions = err.requestOptions;
            retryOptions.headers[ApiConstants.authHeader] = 'Bearer ${response['accessToken']}';
            
            final retryResponse = await DioClient.instance.fetch(retryOptions);
            return handler.resolve(retryResponse);
          }
        } catch (e) {
          // Refresh failed, clear tokens and redirect to login
          await StorageService.clearUserSession();
        }
      }
    }

    handler.next(err);
  }

  Future<Map<String, dynamic>?> _refreshToken(String refreshToken) async {
    try {
      final dio = Dio(BaseOptions(
        baseUrl: DioClient.instance.options.baseUrl,
        headers: {ApiConstants.contentType: ApiConstants.applicationJson},
      ));

      final response = await dio.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      return response.data;
    } catch (e) {
      return null;
    }
  }
}

// Logging Interceptor (Debug mode only)
class LoggingInterceptor extends Interceptor {
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 50,
      colors: true,
      printEmojis: true,
    ),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i('''
🚀 REQUEST
${options.method} ${options.uri}
Headers: ${options.headers}
Data: ${options.data}
''');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i('''
✅ RESPONSE
${response.statusCode} ${response.requestOptions.uri}
Data: ${response.data}
''');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e('''
❌ ERROR
${err.response?.statusCode} ${err.requestOptions.uri}
Message: ${err.message}
Data: ${err.response?.data}
''');
    handler.next(err);
  }
}

// Retry Interceptor
class RetryInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final shouldRetry = _shouldRetry(err);
    
    if (shouldRetry) {
      final retryCount = err.requestOptions.extra['retryCount'] ?? 0;
      
      if (retryCount < AppConstants.maxRetries) {
        err.requestOptions.extra['retryCount'] = retryCount + 1;
        
        // Wait before retrying
        await Future.delayed(Duration(seconds: retryCount + 1));
        
        try {
          final response = await DioClient.instance.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          // Continue with original error if retry fails
        }
      }
    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    // Retry on network errors and server errors (5xx)
    return err.type == DioExceptionType.connectionTimeout ||
           err.type == DioExceptionType.sendTimeout ||
           err.type == DioExceptionType.receiveTimeout ||
           err.type == DioExceptionType.unknown ||
           (err.response?.statusCode != null && err.response!.statusCode! >= 500);
  }
}

// Response Cache Interceptor
class CacheInterceptor extends Interceptor {
  final Map<String, CacheItem> _cache = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Only cache GET requests
    if (options.method.toUpperCase() != 'GET') {
      return handler.next(options);
    }

    final cacheKey = _getCacheKey(options);
    final cacheItem = _cache[cacheKey];

    if (cacheItem != null && !cacheItem.isExpired) {
      // Return cached response
      final response = Response(
        requestOptions: options,
        data: cacheItem.data,
        statusCode: 200,
      );
      return handler.resolve(response);
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Cache successful GET responses
    if (response.requestOptions.method.toUpperCase() == 'GET' && 
        response.statusCode == 200) {
      final cacheKey = _getCacheKey(response.requestOptions);
      _cache[cacheKey] = CacheItem(
        data: response.data,
        timestamp: DateTime.now(),
        expiry: AppConstants.shortCacheExpiry,
      );
    }

    handler.next(response);
  }

  String _getCacheKey(RequestOptions options) {
    return '${options.method}_${options.uri}_${options.queryParameters}';
  }

  void clearCache() {
    _cache.clear();
  }
}

class CacheItem {
  final dynamic data;
  final DateTime timestamp;
  final Duration expiry;

  CacheItem({
    required this.data,
    required this.timestamp,
    required this.expiry,
  });

  bool get isExpired => DateTime.now().difference(timestamp) > expiry;
}
