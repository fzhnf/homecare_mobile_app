import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Interceptor for adding authentication token to requests.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._prefs);

  final SharedPreferences _prefs;
  static const String tokenKey = 'auth_token';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _prefs.getString(tokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 Unauthorized - token expired
    if (err.response?.statusCode == 401) {
      // Clear stored token
      _prefs.remove(tokenKey);
      // You might want to navigate to login here or emit an event
    }
    handler.next(err);
  }

  /// Save auth token after successful login.
  static Future<void> saveToken(SharedPreferences prefs, String token) async {
    await prefs.setString(tokenKey, token);
  }

  /// Clear auth token on logout.
  static Future<void> clearToken(SharedPreferences prefs) async {
    await prefs.remove(tokenKey);
  }

  /// Check if user is authenticated.
  static bool isAuthenticated(SharedPreferences prefs) {
    final token = prefs.getString(tokenKey);
    return token != null && token.isNotEmpty;
  }
}

/// Interceptor for logging requests and responses (debug only).
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('🌐 REQUEST[${options.method}] => PATH: ${options.path}');
    if (options.queryParameters.isNotEmpty) {
      debugPrint('   Query: ${options.queryParameters}');
    }
    if (options.data != null) {
      debugPrint('   Body: ${options.data}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint(
      '✅ RESPONSE[${response.statusCode}] <= PATH: ${response.requestOptions.path}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '❌ ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}',
    );
    debugPrint('   Message: ${err.message}');
    if (err.response?.data != null) {
      debugPrint('   Data: ${err.response?.data}');
    }
    handler.next(err);
  }
}

/// Interceptor for handling common errors.
class ErrorHandlerInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Transform error responses to more useful format
    if (err.response != null) {
      final data = err.response?.data;
      if (data is Map<String, dynamic>) {
        // Laravel validation errors
        if (data.containsKey('errors')) {
          final errors = data['errors'] as Map<String, dynamic>;
          final messages = errors.values
              .expand((e) => e is List ? e : [e])
              .map((e) => e.toString())
              .toList();
          err = DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: messages.join('\n'),
            message: messages.first,
          );
        } else if (data.containsKey('message')) {
          err = DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: data['message'],
            message: data['message'],
          );
        }
      }
    }
    handler.next(err);
  }
}
