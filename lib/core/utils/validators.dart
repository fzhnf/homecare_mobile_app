/// Form validation utilities.
class Validators {
  Validators._();

  /// Validate required field.
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'Field ini'} wajib diisi';
    }
    return null;
  }

  /// Validate email format.
  static String? email(String? value) {
    if (value == null || value.isEmpty) return null;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Validate phone number.
  static String? phone(String? value) {
    if (value == null || value.isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) {
      return 'Nomor telepon harus 10-15 digit';
    }
    return null;
  }

  /// Validate minimum length.
  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    if (value.length < min) {
      return '${fieldName ?? 'Field ini'} minimal $min karakter';
    }
    return null;
  }

  /// Validate maximum length.
  static String? maxLength(String? value, int max, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    if (value.length > max) {
      return '${fieldName ?? 'Field ini'} maksimal $max karakter';
    }
    return null;
  }

  /// Validate numeric value.
  static String? numeric(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    if (double.tryParse(value.replaceAll(',', '.')) == null) {
      return '${fieldName ?? 'Field ini'} harus berupa angka';
    }
    return null;
  }

  /// Validate positive number.
  static String? positiveNumber(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) return null;
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null || number <= 0) {
      return '${fieldName ?? 'Field ini'} harus lebih dari 0';
    }
    return null;
  }

  /// Validate date not in future.
  static String? notFutureDate(DateTime? value, {String? fieldName}) {
    if (value == null) return null;
    if (value.isAfter(DateTime.now())) {
      return '${fieldName ?? 'Tanggal'} tidak boleh di masa depan';
    }
    return null;
  }

  /// Validate date not in past.
  static String? notPastDate(DateTime? value, {String? fieldName}) {
    if (value == null) return null;
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    if (value.isBefore(startOfToday)) {
      return '${fieldName ?? 'Tanggal'} tidak boleh di masa lalu';
    }
    return null;
  }

  /// Validate MRN format.
  static String? mrn(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length > 20) {
      return 'MRN maksimal 20 karakter';
    }
    return null;
  }

  /// Validate Indonesian NIK (16 digits).
  static String? nik(String? value) {
    if (value == null || value.isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 16) {
      return 'NIK harus 16 digit';
    }
    return null;
  }

  /// Combine multiple validators.
  static String? combine(
    String? value,
    List<String? Function(String?)> validators,
  ) {
    for (final validator in validators) {
      final error = validator(value);
      if (error != null) return error;
    }
    return null;
  }
}
