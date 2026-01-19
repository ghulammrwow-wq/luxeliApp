class AppConfig {
  final String appName;
  final String apiUrl;
  final bool debugMode;
  final String environment;

  AppConfig({
    required this.appName,
    required this.apiUrl,
    required this.debugMode,
    required this.environment,
  });

  /// Development Config
  static AppConfig get dev {
    return AppConfig(
      appName: 'Luxeli App - Development',
      apiUrl: 'https://luxeli-superadmin.vercel.app',
      debugMode: true,
      environment: 'development',
    );
  }

  /// Staging Config
  static AppConfig get staging {
    return AppConfig(
      appName: 'Luxeli App - Staging',
      apiUrl: 'https://luxeli-superadmin.vercel.app',
      debugMode: true,
      environment: 'staging',
    );
  }

  /// Production Config
  static AppConfig get prod {
    return AppConfig(
      appName: 'Luxeli App',
      apiUrl: 'https://luxeli-superadmin.vercel.app',
      debugMode: false,
      environment: 'production',
    );
  }

  /// -------------------
  /// Rooms Endpoints
  /// -------------------
  String get rooms => '$apiUrl/api/partner/rooms';
  String get updateRoomByName => '$apiUrl/api/partner/rooms/update-by-name';
  String roomById(String id) => '$apiUrl/api/partner/rooms/$id';
  String roomHistory(String id) => '$apiUrl/api/partner/rooms/$id/history';
  String roomQrCode(String id) => '$apiUrl/api/partner/rooms/$id/qr-code';
  String get dailyRoomStats => '$apiUrl/api/partner/rooms/daily-stats';
  String get weeklyRoomStats => '$apiUrl/api/partner/rooms/weekly-stats';

  /// -------------------
  /// Guests Endpoints
  /// -------------------
  String publicRoomVerify(String partnerId, String roomId) =>
      '$apiUrl/api/partner/public/room?partnerId=$partnerId&roomId=$roomId';
  String get requestsManagement => '$apiUrl/api/partner/requests-management';
  String get roomRequests => '$apiUrl/api/partner/housekeeping-requests';
  String guestById(String id) => '$apiUrl/api/partner/guests/$id';
  String get guests => '$apiUrl/api/partner/guests';
  String get createGuestRequest => '$apiUrl/api/partner/housekeeping-requests';
}
