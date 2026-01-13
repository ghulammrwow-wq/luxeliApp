import 'package:intl/intl.dart';

/// Guest model representing a hotel guest
class Guest {
  final String guestId;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final String roomId;
  final String? roomName;
  final String? nationality;
  final int? numberOfGuests;
  final String? token;

  Guest({
    required this.guestId,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.checkInDate,
    required this.checkOutDate,
    required this.roomId,
    this.roomName,
    this.nationality,
    this.numberOfGuests,
    this.token,
  });

  /// Create Guest from JSON
  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      guestId: json['guestId'] ?? json['_id'] ?? '',
      guestName: json['guestName'] ?? json['name'] ?? '',
      guestEmail: json['guestEmail'] ?? json['email'] ?? '',
      guestPhone: json['guestPhone'] ?? json['phone'] ?? '',
      checkInDate: _parseDate(json['checkInDate'] ?? json['checkIn']),
      checkOutDate: _parseDate(json['checkOutDate'] ?? json['checkOut']),
      roomId: json['roomId'] ?? '',
      roomName: json['roomName'],
      nationality: json['nationality'],
      numberOfGuests: json['numberOfGuests'] ?? json['guestCount'],
      token: json['token'] ?? json['accessToken'] ?? json['guestToken'],
    );
  }

  /// Parse date from various formats
  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();

    if (date is DateTime) return date;

    if (date is String) {
      try {
        // Try ISO 8601 format first
        return DateTime.parse(date);
      } catch (e) {
        // Try common date formats
        final formats = [
          'yyyy-MM-dd',
          'dd/MM/yyyy',
          'MM/dd/yyyy',
          'dd-MM-yyyy',
        ];

        for (final format in formats) {
          try {
            return DateFormat(format).parse(date);
          } catch (e) {
            continue;
          }
        }

        // If all parsing fails, return current date
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  /// Convert Guest to JSON
  Map<String, dynamic> toJson() {
    return {
      'guestId': guestId,
      'guestName': guestName,
      'guestEmail': guestEmail,
      'guestPhone': guestPhone,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'roomId': roomId,
      if (roomName != null) 'roomName': roomName,
      if (nationality != null) 'nationality': nationality,
      if (numberOfGuests != null) 'numberOfGuests': numberOfGuests,
      if (token != null) 'token': token,
    };
  }

  /// Get formatted check-in date
  String get formattedCheckIn => DateFormat('MMM dd, yyyy').format(checkInDate);

  /// Get formatted check-out date
  String get formattedCheckOut =>
      DateFormat('MMM dd, yyyy').format(checkOutDate);

  /// Get stay duration in days
  int get stayDuration => checkOutDate.difference(checkInDate).inDays;

  /// Check if guest is currently checked in
  bool get isCurrentlyCheckedIn {
    final now = DateTime.now();
    return now.isAfter(checkInDate) && now.isBefore(checkOutDate);
  }

  /// Get days remaining in stay
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(checkOutDate)) return 0;
    return checkOutDate.difference(now).inDays;
  }

  @override
  String toString() {
    return 'Guest(id: $guestId, name: $guestName, room: $roomId)';
  }

  /// Copy with method for creating modified copies
  Guest copyWith({
    String? guestId,
    String? guestName,
    String? guestEmail,
    String? guestPhone,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    String? roomId,
    String? roomName,
    String? nationality,
    int? numberOfGuests,
    String? token,
  }) {
    return Guest(
      guestId: guestId ?? this.guestId,
      guestName: guestName ?? this.guestName,
      guestEmail: guestEmail ?? this.guestEmail,
      guestPhone: guestPhone ?? this.guestPhone,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      nationality: nationality ?? this.nationality,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      token: token ?? this.token,
    );
  }
}
