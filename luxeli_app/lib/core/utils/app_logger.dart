class AppLogger {
  static void log(String message) {
    print('[AppLogger] $message');
  }

  static void error(String message, [Object? error]) {
    print('[AppLogger Error] $message');
    if (error != null) {
      print(error);
    }
  }
}

