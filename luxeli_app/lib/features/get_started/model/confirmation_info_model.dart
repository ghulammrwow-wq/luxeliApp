class ConfirmationInfo {
  final String fullName;
  final String phoneNumber;
  final String checkIn;
  final String checkOut;

  ConfirmationInfo({
    required this.fullName,
    required this.phoneNumber,
    required this.checkIn,
    required this.checkOut,
  });

  // Create a ConfirmationInfo from QR code data string
  factory ConfirmationInfo.fromQrData(String qrData) {
    // Parse the QR code data
    // Expected format: "name:John Doe;phone:+1234567890;checkin:2023-01-15 10:30;checkout:2023-01-16 10:30"
    final dataMap = <String, String>{};

    // Split by semicolon to get key-value pairs
    final pairs = qrData.split(';');
    for (final pair in pairs) {
      final parts = pair.split(':');
      if (parts.length == 2) {
        dataMap[parts[0].trim()] = parts[1].trim();
      }
    }

    return ConfirmationInfo(
      fullName: dataMap['name'] ?? 'Unknown Guest',
      phoneNumber: dataMap['phone'] ?? 'Unknown',
      checkIn: dataMap['checkin'] ?? 'Unknown',
      checkOut: dataMap['checkout'] ?? 'Unknown',
    );
  }

  // Create a ConfirmationInfo from JSON (for API responses)
  factory ConfirmationInfo.fromJson(Map<String, dynamic> json) {
    return ConfirmationInfo(
      fullName: json['fullName'] as String? ?? 'Unknown Guest',
      phoneNumber: json['phoneNumber'] as String? ?? 'Unknown',
      checkIn: json['checkIn'] as String? ?? 'Unknown',
      checkOut: json['checkOut'] as String? ?? 'Unknown',
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'checkIn': checkIn,
      'checkOut': checkOut,
    };
  }
}
