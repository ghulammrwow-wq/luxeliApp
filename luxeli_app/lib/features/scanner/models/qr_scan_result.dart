import 'dart:convert';

/// QR Scan Result model for parsing scanned QR code data
class QRScanResult {
  final String roomId;
  final String roomName;
  final Map<String, dynamic>? additionalData;

  QRScanResult({
    required this.roomId,
    required this.roomName,
    this.additionalData,
  });

  /// Parse QR code data (expects JSON format)
  /// Example: {"roomId": "room123", "roomName": "Room 101"}
  factory QRScanResult.fromQRData(String qrData) {
    try {
      // Try to parse as JSON
      final Map<String, dynamic> data = jsonDecode(qrData);

      final roomId = data['roomId'] ?? data['id'] ?? '';
      final roomName = data['roomName'] ?? data['name'] ?? '';

      if (roomId.isEmpty) {
        throw Exception('QR code does not contain roomId');
      }

      // Store any additional data
      final additionalData = Map<String, dynamic>.from(data);
      additionalData.remove('roomId');
      additionalData.remove('roomName');
      additionalData.remove('id');
      additionalData.remove('name');

      return QRScanResult(
        roomId: roomId,
        roomName: roomName,
        additionalData: additionalData.isNotEmpty ? additionalData : null,
      );
    } catch (e) {
      // If JSON parsing fails, try simple key-value format
      // Example: "roomId:room123;roomName:Room 101"
      return QRScanResult._fromKeyValueFormat(qrData);
    }
  }

  /// Parse key-value format QR data
  factory QRScanResult._fromKeyValueFormat(String qrData) {
    final dataMap = <String, String>{};
    final pairs = qrData.split(';');

    for (final pair in pairs) {
      final parts = pair.split(':');
      if (parts.length == 2) {
        dataMap[parts[0].trim()] = parts[1].trim();
      }
    }

    final roomId = dataMap['roomId'] ?? dataMap['id'] ?? '';
    final roomName = dataMap['roomName'] ?? dataMap['name'] ?? '';

    if (roomId.isEmpty) {
      throw Exception('QR code does not contain roomId');
    }

    // Store any additional data
    dataMap.remove('roomId');
    dataMap.remove('roomName');
    dataMap.remove('id');
    dataMap.remove('name');

    return QRScanResult(
      roomId: roomId,
      roomName: roomName,
      additionalData: dataMap.isNotEmpty ? dataMap : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'roomName': roomName,
      if (additionalData != null) ...additionalData!,
    };
  }

  @override
  String toString() {
    return 'QRScanResult(roomId: $roomId, roomName: $roomName)';
  }
}
