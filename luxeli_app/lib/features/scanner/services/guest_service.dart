import '../../../core/services/api_client.dart';
import 'package:flutter/foundation.dart';
import '../models/guest_model.dart';

/// Service for Guest-related API calls
class GuestService {
  final ApiClient apiClient;

  GuestService(this.apiClient);

  /// Fetch guest details by their unique MongoDB guest ID
  Future<Guest> fetchGuestById(String guestId) async {
    try {
      debugPrint('Fetching guest profile for guestId: $guestId');

      final endpoint = apiClient.config.guestById(guestId);
      final response = await apiClient.get(endpoint);

      // LOGGING RAW RESPONSE
      debugPrint('📡 RAW API RESPONSE (Guest Profile):');
      debugPrint('   Status: ${response.statusCode}');
      debugPrint('   Body:   ${response.data}');

      if (response.success && response.data != null) {
        final guestData = response.data is Map
            ? response.data['guest'] ?? response.data['data'] ?? response.data
            : response.data;

        if (guestData is Map<String, dynamic>) {
          final guest = Guest.fromJson(guestData);
          debugPrint('Guest details fetched: ${guest.guestName}');
          return guest;
        } else {
          throw Exception('Invalid guest profile format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch guest profile');
      }
    } catch (e) {
      debugPrint('Error fetching guest profile: $e');
      rethrow;
    }
  }

  /// Search room-requests list to find which Guest ID is linked to this Room (internal ID)
  Future<String> fetchGuestIdByRoomId(String roomId) async {
    try {
      debugPrint('Searching room-requests for room ID: $roomId');

      final endpoint = apiClient.config.roomRequests;
      final response = await apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final rawData = response.data is Map
            ? response.data['data'] ??
                  response.data['requests'] ??
                  response.data
            : response.data;

        if (rawData is List) {
          debugPrint(
            'Scanning ${rawData.length} requests for room name match...',
          );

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
              debugPrint('Found linked guestId: $guestId for room: $roomId');
              return guestId;
            }
          }
        }
      }
      throw Exception('No active guest request found for room $roomId');
    } catch (e) {
      debugPrint('Error finding guest ID for room: $e');
      rethrow;
    }
  }

  /// Fetch guest directly using Partner ID and Room ID
  Future<Guest?> fetchGuestByRoomId({
    required String partnerId,
    required String roomId,
  }) async {
    try {
      debugPrint('Fetching guest for partnerId: $partnerId, roomId: $roomId');

      // endpoint: /api/partner/public/room?partnerId=...&roomId=...
      final endpoint = apiClient.config.publicRoomVerify(partnerId, roomId);
      final response = await apiClient.get(endpoint);

      // LOGGING RAW RESPONSE TO FIND TOKEN
      debugPrint('📡 RAW API RESPONSE (Guest/Room Verification):');
      debugPrint('   Status: ${response.statusCode}');
      debugPrint('   Body:   ${response.data}');

      if (response.success && response.data != null) {
        // The user says the response structure is:
        // {
        //     "success": true,
        //     "data": {
        //         "guestId": "...",
        //         "guestName": "...",
        //         ...
        //     }
        // }
        // So response.data IS the "data" object (ApiClient handles the 'data' key wrapper usually, or we check both)

        final responseData = response.data;

        // Handling the specific structure shown by user
        final guestData =
            responseData is Map && responseData.containsKey('data')
            ? responseData['data']
            : responseData;

        if (guestData is Map<String, dynamic>) {
          // Check if it's a valid guest object (has guestId/guestName)
          if (guestData['guestName'] != null) {
            final guest = Guest.fromJson(guestData);
            debugPrint('Guest found via public room API: ${guest.guestName}');
            return guest;
          }
        }
      }

      debugPrint('No guest data found in public API response');
      return null;
    } catch (e) {
      debugPrint('Error fetching guest by room/partner: $e');
      return null;
    }
  }

  /// Fetch all guests (optional - for future use)
  Future<List<Guest>> fetchAllGuests() async {
    try {
      debugPrint('Fetching all guests');

      final response = await apiClient.get(apiClient.config.guests);

      if (response.success && response.data != null) {
        final guestsData = response.data is Map
            ? response.data['guests'] ?? response.data['data'] ?? []
            : response.data;

        if (guestsData is List) {
          final guests = guestsData
              .map((json) => Guest.fromJson(json as Map<String, dynamic>))
              .toList();
          debugPrint('Fetched ${guests.length} guests');
          return guests;
        } else {
          throw Exception('Invalid guests data format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch guests');
      }
    } catch (e) {
      debugPrint('Error fetching guests: $e');
      rethrow;
    }
  }

  /// Check out guest (optional - for future use)
  Future<void> checkOutGuest(String guestId) async {
    try {
      debugPrint('Checking out guest: $guestId');

      final endpoint = '${apiClient.config.guests}/$guestId/checkout';
      final response = await apiClient.post(endpoint);

      if (response.success) {
        debugPrint('Guest checked out successfully');
      } else {
        throw Exception(response.error ?? 'Failed to check out guest');
      }
    } catch (e) {
      debugPrint('Error checking out guest: $e');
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
      debugPrint('Submitting access request for room: $roomId');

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
        debugPrint('Access request submitted successfully');
      } else {
        throw Exception(response.error ?? 'Failed to submit request');
      }
    } catch (e) {
      debugPrint('Error submitting request: $e');
      rethrow;
    }
  }
}
