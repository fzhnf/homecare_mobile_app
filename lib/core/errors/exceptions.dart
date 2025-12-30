/// Base exception class for custom exceptions.
abstract class AppException implements Exception {
  const AppException({this.message, this.code});

  final String? message;
  final String? code;

  @override
  String toString() => message ?? 'AppException: $code';
}

/// Exception thrown when server returns an error.
class ServerException extends AppException {
  const ServerException({
    super.message,
    super.code,
    this.statusCode,
    this.errors,
  });

  final int? statusCode;
  final Map<String, dynamic>? errors;
}

/// Exception thrown when network is unavailable.
class NetworkException extends AppException {
  const NetworkException({super.message = 'Network connection unavailable'});
}

/// Exception thrown when cache operation fails.
class CacheException extends AppException {
  const CacheException({super.message = 'Cache operation failed'});
}

/// Exception thrown when authentication fails.
class AuthException extends AppException {
  const AuthException({super.message = 'Authentication failed'});
}

/// Exception thrown when resource is not found.
class NotFoundException extends AppException {
  const NotFoundException({super.message = 'Resource not found'});
}

/// Exception thrown when validation fails.
class ValidationException extends AppException {
  const ValidationException({
    super.message,
    this.fieldErrors,
  });

  final Map<String, String>? fieldErrors;
}
