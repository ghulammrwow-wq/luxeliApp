import '../../../core/services/api_client.dart';

import '../../../core/utils/app_logger.dart';
import '../models/guest_model.dart';

/// Service for Guest-related API calls
class GuestService {
  final ApiClient apiClient;

  GuestService(this.apiClient);

  /// Fetch guest by room ID from MongoDB
  /// Returns Guest object if found, throws exception if not found or error occurs
  Future<Guest> fetchGuestByRoomId(String roomId) async {
    try {
      AppLogger.log('Fetching guest data for roomId: $roomId');

      final endpoint = apiClient.config.guestByRoomId(roomId);
      final response = await apiClient.get(endpoint);

      // LOGGING RAW RESPONSE
      AppLogger.log('📡 RAW API RESPONSE (Guest):');
      AppLogger.log('   Status: ${response.statusCode}');
      AppLogger.log('   Body:   ${response.data}');

      if (response.success && response.data != null) {
        // Handle different response structures
        final guestData = response.data is Map
            ? response.data['guest'] ?? response.data['data'] ?? response.data
            : response.data;

        if (guestData is Map<String, dynamic>) {
          final guest = Guest.fromJson(guestData);
          AppLogger.log('Guest fetched successfully: ${guest.guestName}');
          return guest;
        } else if (guestData is List && guestData.isNotEmpty) {
          // If API returns array, take first guest
          final guest = Guest.fromJson(guestData[0] as Map<String, dynamic>);
          AppLogger.log('Guest fetched successfully: ${guest.guestName}');
          return guest;
        } else {
          throw Exception('No guest found for room $roomId');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch guest data');
      }
    } catch (e) {
      AppLogger.logError('Error fetching guest: $e');
      rethrow;
    }
  }

  /// Fetch guest by guest ID (optional - for future use)
  Future<Guest> fetchGuestById(String guestId) async {
    try {
      AppLogger.log('Fetching guest data for guestId: $guestId');

      final endpoint = '${apiClient.config.guests}/$guestId';
      final response = await apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final guestData = response.data is Map
            ? response.data['guest'] ?? response.data['data'] ?? response.data
            : response.data;

        if (guestData is Map<String, dynamic>) {
          final guest = Guest.fromJson(guestData);
          AppLogger.log('Guest fetched successfully: ${guest.guestName}');
          return guest;
        } else {
          throw Exception('Invalid guest data format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch guest data');
      }
    } catch (e) {
      AppLogger.logError('Error fetching guest: $e');
      rethrow;
    }
  }

  /// Fetch all guests (optional - for future use)
  Future<List<Guest>> fetchAllGuests() async {
    try {
      AppLogger.log('Fetching all guests');

      final response = await apiClient.get(apiClient.config.guests);

      if (response.success && response.data != null) {
        final guestsData = response.data is Map
            ? response.data['guests'] ?? response.data['data'] ?? []
            : response.data;

        if (guestsData is List) {
          final guests = guestsData
              .map((json) => Guest.fromJson(json as Map<String, dynamic>))
              .toList();
          AppLogger.log('Fetched ${guests.length} guests');
          return guests;
        } else {
          throw Exception('Invalid guests data format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch guests');
      }
    } catch (e) {
      AppLogger.logError('Error fetching guests: $e');
      rethrow;
    }
  }

  /// Check out guest (optional - for future use)
  Future<void> checkOutGuest(String guestId) async {
    try {
      AppLogger.log('Checking out guest: $guestId');

      final endpoint = '${apiClient.config.guests}/$guestId/checkout';
      final response = await apiClient.post(endpoint);

      if (response.success) {
        AppLogger.log('Guest checked out successfully');
      } else {
        throw Exception(response.error ?? 'Failed to check out guest');
      }
    } catch (e) {
      AppLogger.logError('Error checking out guest: $e');
      rethrow;
    }
  }
}
