import 'package:flutter/foundation.dart';

/// Utilitas pencatatan log terstruktur yang aman untuk mode pengembangan.
///
/// Seluruh pesan log hanya dicetak ketika [kDebugMode] bernilai `true`
/// dan disaring agar tidak membocorkan token, password, atau API key.
class Logger {
  static final RegExp _sensitivePattern = RegExp(
    r'(token|password|api_key|apikey|secret|pin)\s*[:=]\s*\S+',
    caseSensitive: false,
  );

  static String _redact(String message) {
    return message.replaceAll(_sensitivePattern, '[REDACTED_CREDENTIAL]');
  }

  static void _emit(String level, String message) {
    if (!kDebugMode) return;
    debugPrint('[$level] ${_redact(message)}');
  }

  /// Mencatat pesan level debug.
  static void debug(String message) => _emit('DEBUG', message);

  /// Mencatat pesan informasi umum.
  static void info(String message) => _emit('INFO', message);

  /// Mencatat peringatan non-fatal.
  static void warning(String message) => _emit('WARN', message);

  /// Mencatat kegagalan atau pengecualian.
  static void error(String message) => _emit('ERROR', message);
}
