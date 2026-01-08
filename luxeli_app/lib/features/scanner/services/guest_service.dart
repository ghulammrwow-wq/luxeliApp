import '../../../core/services/api_client.dart';

import '../../../core/utils/app_logger.dart';
import '../models/guest_model.dart';

/// Service for Guest-related API calls
class GuestService {
  final ApiClient apiClient;

  GuestService(this.apiClient);

  /// Fetch guest details by their unique MongoDB guest ID
  Future<Guest> fetchGuestById(String guestId) async {
    try {
      AppLogger.log('Fetching guest profile for guestId: $guestId');

      final endpoint = apiClient.config.guestById(guestId);
      final response = await apiClient.get(endpoint);

      // LOGGING RAW RESPONSE
      AppLogger.log('📡 RAW API RESPONSE (Guest Profile):');
      AppLogger.log('   Status: ${response.statusCode}');
      AppLogger.log('   Body:   ${response.data}');

      if (response.success && response.data != null) {
        final guestData = response.data is Map
            ? response.data['guest'] ?? response.data['data'] ?? response.data
            : response.data;

        if (guestData is Map<String, dynamic>) {
          final guest = Guest.fromJson(guestData);
          AppLogger.log('Guest details fetched: ${guest.guestName}');
          return guest;
        } else {
          throw Exception('Invalid guest profile format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch guest profile');
      }
    } catch (e) {
      AppLogger.logError('Error fetching guest profile: $e');
      rethrow;
    }
  }

  /// Search room-requests list to find which Guest ID is linked to this Room (internal ID)
  Future<String> fetchGuestIdByRoomId(String roomId) async {
    try {
      AppLogger.log('Searching room-requests for room ID: $roomId');

      final endpoint = apiClient.config.roomRequests;
      final response = await apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final rawData = response.data is Map
            ? response.data['data'] ??
                  response.data['requests'] ??
                  response.data
            : response.data;

        if (rawData is List) {
          AppLogger.log(
            'Scanning ${rawData.length} requests for room name match...',
          );

          // Debug: log the first 3 requests to see structure
          for (var i = 0; i < rawData.length && i < 3; i++) {
            AppLogger.log(
              'Sample Request $i: roomId=${rawData[i]['roomId']}, roomName=${rawData[i]['roomName']}',
            );
          }

          // Look for matching roomId (internal name like "07") in the requests list
          final match = rawData.firstWhere(
            (req) =>
                req['roomId']?.toString() == roomId ||
                req['roomName']?.toString() == roomId ||
                req['room_name']?.toString() == roomId ||
                req['internalRoomId']?.toString() == roomId ||
                req['internalId']?.toString() == roomId ||
                req['room_id']?.toString() == roomId ||
                req['id']?.toString() == roomId,
            orElse: () => null,
          );

          if (match != null) {
            // Comprehensive fallbacks for guest ID
            final guestId =
                match['guestId']?.toString() ??
                match['guest']?.toString() ??
                match['guest_id']?.toString() ??
                match['user_id']?.toString() ??
                match['userId']?.toString();
            if (guestId != null && guestId.isNotEmpty) {
              AppLogger.log('Found linked guestId: $guestId for room: $roomId');
              return guestId;
            }
          }
        }
      }
      throw Exception('No active guest request found for room $roomId');
    } catch (e) {
      AppLogger.logError('Error finding guest ID for room: $e');
      rethrow;
    }
  }

  /// Fetch guest directly using Partner ID and Room ID
  Future<Guest?> fetchGuestByRoomId({
    required String partnerId,
    required String roomId,
  }) async {
    try {
      AppLogger.log(
        'Fetching guest for partnerId: $partnerId, roomId: $roomId',
      );

      // Use the public room endpoint which returns nested guest data
      final endpoint = apiClient.config.publicRoomVerify(partnerId, roomId);
      final response = await apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final roomData = response.data is Map
            ? response.data['room'] ?? response.data['data'] ?? response.data
            : response.data;

        if (roomData is Map<String, dynamic> && roomData['guest'] != null) {
          final guest = Guest.fromJson(roomData['guest']);
          AppLogger.log('Guest found via public room API: ${guest.guestName}');
          return guest;
        }
      }

      AppLogger.log('No guest data found in public API response');
      return null;
    } catch (e) {
      AppLogger.logError('Error fetching guest by room/partner: $e');
      return null; // Return null instead of throwing for graceful handling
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

  /// Submit access request for a room
  Future<void> submitAccessRequest({
    required String roomId,
    required String roomName,
    required String guestName,
    required String guestPhone,
    String? partnerId,
  }) async {
    try {
      AppLogger.log('Submitting access request for room: $roomId');

      final endpoint = apiClient.config.createGuestRequest;
      final data = {
        'partnerId': partnerId ?? '',
        'roomId': roomId,
        'roomName': roomName,
        'guestName': guestName,
        'guestPhone': guestPhone,
        'requestTime': DateTime.now().toIso8601String(),
      };

      final response = await apiClient.post(endpoint, body: data);

      if (response.success) {
        AppLogger.log('Access request submitted successfully');
      } else {
        throw Exception(response.error ?? 'Failed to submit request');
      }
    } catch (e) {
      AppLogger.logError('Error submitting request: $e');
      rethrow;
    }
  }
}
