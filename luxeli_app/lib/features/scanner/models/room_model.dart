import 'guest_model.dart';

/// Room status enum
enum RoomStatus {
  empty,
  occupied,
  full;

  /// Parse room status from string
  static RoomStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'empty':
      case 'available':
        return RoomStatus.empty;
      case 'occupied':
        return RoomStatus.occupied;
      case 'full':
        return RoomStatus.full;
      default:
        return RoomStatus.empty;
    }
  }

  /// Convert to string
  String toJson() => name;
}

/// Room model representing a hotel room
class Room {
  final String roomId;
  final String roomName;
  final RoomStatus roomStatus;
  final String? roomType;
  final int? capacity;
  final String? floor;
  final String? partnerId;
  final Guest? guest;

  Room({
    required this.roomId,
    required this.roomName,
    required this.roomStatus,
    this.roomType,
    this.capacity,
    this.floor,
    this.partnerId,
    this.guest,
  });

  /// Create Room from JSON
  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      // Prioritize _id (MongoDB ID) over 'roomId' (which might be internal hotel number like "09")
      roomId: json['_id'] ?? json['roomId'] ?? '',
      roomName: json['roomName'] ?? json['name'] ?? '',
      roomStatus: RoomStatus.fromString(
        json['roomStatus'] ?? json['status'] ?? 'empty',
      ),
      roomType: json['roomType'] ?? json['type'],
      capacity: json['capacity'],
      floor: json['floor']?.toString(),
      partnerId:
          json['partnerId'] ??
          json['partner_id'] ??
          json['partner']?.toString(),
      guest: json['guest'] != null ? Guest.fromJson(json['guest']) : null,
    );
  }

  /// Convert Room to JSON
  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'roomName': roomName,
      'roomStatus': roomStatus.toJson(),
      if (roomType != null) 'roomType': roomType,
      if (capacity != null) 'capacity': capacity,
      if (floor != null) 'floor': floor,
      if (partnerId != null) 'partnerId': partnerId,
      if (guest != null) 'guest': guest!.toJson(),
    };
  }

  /// Check if room is available
  bool get isAvailable => roomStatus == RoomStatus.empty;

  /// Check if room is occupied
  bool get isOccupied =>
      roomStatus == RoomStatus.occupied || roomStatus == RoomStatus.full;

  /// Get status display text
  String get statusText {
    switch (roomStatus) {
      case RoomStatus.empty:
        return 'Available';
      case RoomStatus.occupied:
        return 'Occupied';
      case RoomStatus.full:
        return 'Full';
    }
  }

  @override
  String toString() {
    return 'Room(roomId: $roomId, roomName: $roomName, status: ${roomStatus.name}, guest: ${guest?.guestName})';
  }

  /// Copy with method for creating modified copies
  Room copyWith({
    String? roomId,
    String? roomName,
    RoomStatus? roomStatus,
    String? roomType,
    int? capacity,
    String? floor,
    String? partnerId,
    Guest? guest,
  }) {
    return Room(
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      roomStatus: roomStatus ?? this.roomStatus,
      roomType: roomType ?? this.roomType,
      capacity: capacity ?? this.capacity,
      floor: floor ?? this.floor,
      partnerId: partnerId ?? this.partnerId,
      guest: guest ?? this.guest,
    );
  }
}
