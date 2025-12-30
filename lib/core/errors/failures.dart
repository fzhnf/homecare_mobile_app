import 'package:equatable/equatable.dart';

/// Base failure class for error handling.
abstract class Failure extends Equatable {
  const Failure({this.message, this.code});

  final String? message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// Server-side failure (API errors, validation errors).
class ServerFailure extends Failure {
  const ServerFailure({
    super.message,
    super.code,
    this.statusCode,
    this.errors,
  });

  final int? statusCode;
  final Map<String, List<String>>? errors;

  @override
  List<Object?> get props => [message, code, statusCode, errors];

  /// Get formatted error messages from validation errors.
  String get formattedErrors {
    if (errors == null || errors!.isEmpty) {
      return message ?? 'Terjadi kesalahan pada server';
    }
    return errors!.values.expand((e) => e).join('\n');
  }
}

/// Network failure (no internet, timeout).
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Tidak ada koneksi internet'});
}

/// Cache failure (local storage errors).
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Gagal mengakses penyimpanan lokal'});
}

/// Authentication failure (unauthorized, session expired).
class AuthFailure extends Failure {
  const AuthFailure({
    super.message = 'Sesi telah berakhir, silakan login kembali',
  });
}

/// Not found failure.
class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Data tidak ditemukan'});
}

/// Validation failure (form validation errors).
class ValidationFailure extends Failure {
  const ValidationFailure({super.message, this.fieldErrors});

  final Map<String, String>? fieldErrors;

  @override
  List<Object?> get props => [message, fieldErrors];
}

/// Unknown/unexpected failure.
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'Terjadi kesalahan yang tidak diketahui',
  });
}
