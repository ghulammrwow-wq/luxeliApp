/// API endpoint constants for the Luxeli App
class ApiEndpoints {
  // Base paths
  static const String rooms = '/api/rooms';
  static const String guests = '/api/guests';

  // Room endpoints
  static String getRoomById(String roomId) => '$rooms/$roomId';

  // Guest endpoints
  static String getGuestByRoomId(String roomId) => '$guests/by-room/$roomId';

  // Future endpoints (for reference)
  static const String auth = '/api/auth';
  static const String bookings = '/api/bookings';
  static const String services = '/api/services';
  static const String notifications = '/api/notifications';
}
