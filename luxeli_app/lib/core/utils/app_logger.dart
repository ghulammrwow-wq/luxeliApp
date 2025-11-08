import 'dart:developer' as developer;

class AppLogger {
  static void log(String message) {
    developer.log('[AppLogger] $message');
  }

  static void error(String message, [Object? error]) {
    developer.log('[AppLogger Error] $message');
    if (error != null) {
      developer.log(error.toString());
    }
  }
}

