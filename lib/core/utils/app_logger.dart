import 'package:flutter/foundation.dart';

/// Centralized logging utility for debugging.
/// All logs are conditionally printed only in debug mode.
class AppLogger {
  AppLogger._();

  static const String _tag = 'HomeCare';

  /// Log repository operations
  static void repository(String repoName, String method, [dynamic data]) {
    _log('REPO', '[$repoName] $method', data);
  }

  /// Log BLoC events
  static void bloc(String blocName, String event, [dynamic data]) {
    _log('BLOC', '[$blocName] $event', data);
  }

  /// Log API requests/responses
  static void api(String method, String endpoint, [dynamic data]) {
    _log('API', '$method $endpoint', data);
  }

  /// Log navigation events
  static void navigation(String from, String to, [dynamic data]) {
    _log('NAV', '$from → $to', data);
  }

  /// Log general debug info
  static void debug(String message, [dynamic data]) {
    _log('DEBUG', message, data);
  }

  /// Log info messages
  static void info(String message, [dynamic data]) {
    _log('INFO', message, data);
  }

  /// Log warnings
  static void warning(String message, [dynamic data]) {
    _log('WARN', message, data);
  }

  /// Log errors with optional stack trace
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[$_tag] ❌ ERROR: $message');
      if (error != null) {
        debugPrint('  Error: $error');
      }
      if (stackTrace != null) {
        debugPrint('  StackTrace: $stackTrace');
      }
    }
  }

  static void _log(String level, String message, dynamic data) {
    if (kDebugMode) {
      final emoji = _getEmoji(level);
      if (data != null) {
        debugPrint('[$_tag] $emoji $level: $message');
        debugPrint('  Data: $data');
      } else {
        debugPrint('[$_tag] $emoji $level: $message');
      }
    }
  }

  static String _getEmoji(String level) {
    switch (level) {
      case 'REPO':
        return '📦';
      case 'BLOC':
        return '🔄';
      case 'API':
        return '🌐';
      case 'NAV':
        return '🧭';
      case 'DEBUG':
        return '🔍';
      case 'INFO':
        return 'ℹ️';
      case 'WARN':
        return '⚠️';
      default:
        return '📝';
    }
  }
}
