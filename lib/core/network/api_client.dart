import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_interceptors.dart';

/// HTTP client for API communication.
/// Uses Dio with auth interceptors and error handling.
class ApiClient {
  ApiClient({
    required SharedPreferences prefs,
    String? baseUrl,
    bool enableLogging = false,
  }) : _prefs = prefs {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? _defaultBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor(_prefs));
    _dio.interceptors.add(ErrorHandlerInterceptor());
    if (enableLogging) {
      _dio.interceptors.add(LoggingInterceptor());
    }
  }

  late final Dio _dio;
  final SharedPreferences _prefs;

  // NOTE: Update based on actual backend URL
  static const String _defaultBaseUrl = 'http://10.0.2.2:8000/api/v1';

  /// Get the Dio instance for advanced usage.
  Dio get dio => _dio;

  /// Get the SharedPreferences instance.
  SharedPreferences get prefs => _prefs;

  // ========================================
  // HTTP Methods
  // ========================================

  /// Perform a GET request.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform a POST request.
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform a PUT request.
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Perform a DELETE request.
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Upload a file.
  Future<Response<T>> uploadFile<T>(
    String path, {
    required File file,
    required String fieldName,
    Map<String, dynamic>? additionalFields,
    CancelToken? cancelToken,
    void Function(int, int)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      ...?additionalFields,
    });

    return _dio.post<T>(
      path,
      data: formData,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      options: Options(contentType: 'multipart/form-data'),
    );
  }

  /// Download a file.
  Future<Response> downloadFile(
    String path,
    String savePath, {
    CancelToken? cancelToken,
    void Function(int, int)? onReceiveProgress,
  }) {
    return _dio.download(
      path,
      savePath,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );
  }

  // ========================================
  // Auth Helpers
  // ========================================

  /// Save auth token.
  Future<void> saveToken(String token) {
    return AuthInterceptor.saveToken(_prefs, token);
  }

  /// Clear auth token.
  Future<void> clearToken() {
    return AuthInterceptor.clearToken(_prefs);
  }

  /// Check if authenticated.
  bool get isAuthenticated => AuthInterceptor.isAuthenticated(_prefs);
}
