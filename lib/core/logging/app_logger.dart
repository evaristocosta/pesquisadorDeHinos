import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static void info(String message) {
    debugPrint('[INFO] $message');
  }

  static void warning(String message) {
    debugPrint('[WARN] $message');
  }

  static void error(String message, [Object? error]) {
    final details = error == null ? '' : ' | error: $error';
    debugPrint('[ERROR] $message$details');
  }
}
