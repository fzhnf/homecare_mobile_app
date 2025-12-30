import 'package:intl/intl.dart';

/// Utility class for formatting values.
class Formatters {
  Formatters._();

  // ========================================
  // Date Formatters
  // ========================================

  /// Format: 12 Des 2024
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d MMM yyyy', 'id_ID').format(date);
  }

  /// Format: 12 Des 2024, 14:30
  static String formatDateTime(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);
  }

  /// Format: 14:30
  static String formatTime(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('HH:mm', 'id_ID').format(date);
  }

  /// Format: Senin, 12 Des 2024
  static String formatFullDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);
  }

  /// Format: 12/12/2024
  static String formatShortDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Parse date string to DateTime.
  static DateTime? parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateTime.parse(dateString);
    } catch (_) {
      return null;
    }
  }

  /// Get relative time string (e.g., "2 jam yang lalu").
  static String formatRelativeTime(DateTime? date) {
    if (date == null) return '-';
    
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 30) {
      return formatDate(date);
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  // ========================================
  // Currency Formatters
  // ========================================

  /// Format: Rp 1.000.000
  static String formatCurrency(num? amount) {
    if (amount == null) return 'Rp 0';
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  /// Format: Rp 1.000.000,00
  static String formatCurrencyWithDecimals(num? amount) {
    if (amount == null) return 'Rp 0,00';
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2,
    ).format(amount);
  }

  /// Format: 1.000.000 (no symbol)
  static String formatNumber(num? number) {
    if (number == null) return '0';
    return NumberFormat('#,###', 'id_ID').format(number);
  }

  /// Format percentage: 12,5%
  static String formatPercentage(num? value, {int decimals = 1}) {
    if (value == null) return '0%';
    return '${value.toStringAsFixed(decimals)}%';
  }

  // ========================================
  // Text Formatters
  // ========================================

  /// Capitalize first letter.
  static String capitalize(String? text) {
    if (text == null || text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Capitalize each word.
  static String capitalizeWords(String? text) {
    if (text == null || text.isEmpty) return '';
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }

  /// Truncate text with ellipsis.
  static String truncate(String? text, int maxLength) {
    if (text == null || text.isEmpty) return '';
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Convert snake_case to Title Case.
  static String snakeToTitle(String? text) {
    if (text == null || text.isEmpty) return '';
    return text.split('_').map((word) => capitalize(word)).join(' ');
  }

  // ========================================
  // Phone Formatters
  // ========================================

  /// Format phone number: 0812 3456 7890
  static String formatPhone(String? phone) {
    if (phone == null || phone.isEmpty) return '-';
    // Remove non-digits
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return phone;
    
    // Format as groups of 4
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  // ========================================
  // Medical Record Formatters
  // ========================================

  /// Format MRN with leading zeros: 000001
  static String formatMrn(String? mrn) {
    if (mrn == null || mrn.isEmpty) return '-';
    return mrn.padLeft(6, '0');
  }

  /// Format registration number.
  static String formatNoReg(String? noReg) {
    if (noReg == null || noReg.isEmpty) return '-';
    return noReg;
  }
}
