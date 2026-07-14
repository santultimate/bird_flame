import 'package:flutter/foundation.dart';

/// Debug-only logging — silent in release.
class AppLog {
  static void d(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print(message);
    }
  }

  static void e(String message, [Object? error]) {
    if (kDebugMode) {
      // ignore: avoid_print
      print(error == null ? message : '$message: $error');
    }
  }
}
