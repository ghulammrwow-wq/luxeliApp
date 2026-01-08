import '../../../core/services/api_client.dart';

import '../../../core/utils/app_logger.dart';
import '../models/room_model.dart';

/// Service for Room-related API calls
class RoomService {
  final ApiClient apiClient;

  RoomService(this.apiClient);

  /// Fetch room by room ID from MongoDB
  /// Returns Room object if found, throws exception if not found or error occurs
  Future<Room> fetchRoomById(String partnerId, String roomId) async {
    try {
      AppLogger.log(
        'Fetching public room data for partnerId: $partnerId, roomId: $roomId',
      );

      final endpoint = partnerId.isNotEmpty
          ? apiClient.config.publicRoomVerify(partnerId, roomId)
          : apiClient.config.roomById(roomId);
      final response = await apiClient.get(endpoint);

      // LOGGING RAW RESPONSE
      AppLogger.log('📡 RAW API RESPONSE (Room):');
      AppLogger.log('   Status: ${response.statusCode}');
      AppLogger.log('   Body:   ${response.data}');

      if (response.success && response.data != null) {
        // Handle different response structures
        final roomData = response.data is Map
            ? response.data['room'] ?? response.data['data'] ?? response.data
            : response.data;

        if (roomData is Map<String, dynamic>) {
          final room = Room.fromJson(roomData);
          AppLogger.log(
            'Room fetched successfully: ${room.roomName} (${room.statusText})',
          );
          return room;
        } else {
          throw Exception('Invalid room data format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch room data');
      }
    } catch (e) {
      if (e.toString().contains('404')) {
        AppLogger.log(
          'Room not found (404). Treating as empty/available room.',
        );
        // Return a dummy room with empty status so the flow can continue to Case2
        return Room(
          roomId: roomId,
          roomName: 'Unknown Room',
          roomStatus: RoomStatus.empty,
          partnerId: partnerId,
        );
      }
      AppLogger.logError('Error in fetchRoomById: $e');
      rethrow;
    }
  }

  /// Fetch all rooms (optional - for future use)
  Future<List<Room>> fetchAllRooms() async {
    try {
      AppLogger.log('Fetching all rooms');

      final response = await apiClient.get(apiClient.config.rooms);

      if (response.success && response.data != null) {
        final roomsData = response.data is Map
            ? response.data['rooms'] ?? response.data['data'] ?? []
            : response.data;

        if (roomsData is List) {
          final rooms = roomsData
              .map((json) => Room.fromJson(json as Map<String, dynamic>))
              .toList();
          AppLogger.log('Fetched ${rooms.length} rooms');
          return rooms;
        } else {
          throw Exception('Invalid rooms data format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to fetch rooms');
      }
    } catch (e) {
      AppLogger.logError('Error fetching rooms: $e');
      rethrow;
    }
  }

  /// Update room status (optional - for future use)
  Future<Room> updateRoomStatus(String roomId, RoomStatus newStatus) async {
    try {
      AppLogger.log('Updating room $roomId status to ${newStatus.name}');

      final endpoint = apiClient.config.roomById(roomId);
      final response = await apiClient.put(
        endpoint,
        body: {'roomStatus': newStatus.toJson()},
      );

      if (response.success && response.data != null) {
        final roomData = response.data is Map
            ? response.data['room'] ?? response.data['data'] ?? response.data
            : response.data;

        if (roomData is Map<String, dynamic>) {
          final room = Room.fromJson(roomData);
          AppLogger.log('Room status updated successfully');
          return room;
        } else {
          throw Exception('Invalid room data format');
        }
      } else {
        throw Exception(response.error ?? 'Failed to update room status');
      }
    } catch (e) {
      AppLogger.logError('Error updating room status: $e');
      rethrow;
    }
  }
}
