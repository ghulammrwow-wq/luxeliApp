import 'dart:convert';

/// QR Scan Result model for parsing scanned QR code data
class QRScanResult {
  final String roomId;
  final String roomName;
  final String? partnerId;
  final Map<String, dynamic>? additionalData;

  QRScanResult({
    required this.roomId,
    required this.roomName,
    this.partnerId,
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
      final partnerId = data['partnerId'] ?? data['partner_id'] ?? '';

      if (roomId.isEmpty) {
        throw Exception('QR code does not contain roomId');
      }

      // Store any additional data
      final Map<String, dynamic> additionalData = Map<String, dynamic>.from(
        data,
      );
      additionalData.remove('roomId');
      additionalData.remove('roomName');
      additionalData.remove('partnerId');
      additionalData.remove('partner_id');
      additionalData.remove('id');
      additionalData.remove('name');

      return QRScanResult(
        roomId: roomId,
        roomName: roomName,
        partnerId: partnerId.toString().isNotEmpty
            ? partnerId.toString()
            : null,
        additionalData: additionalData.isNotEmpty ? additionalData : null,
      );
    } catch (e) {
      // If JSON parsing fails, try simple key-value format
      // Example: "roomId:room123;roomName:Room 101"
      return QRScanResult._fromKeyValueFormat(qrData);
    }
  }

  /// Parse key-value format QR data
  /// Supports:
  /// - roomId:xxx;roomName:yyy
  /// - roomId=xxx&roomName=yyy
  factory QRScanResult._fromKeyValueFormat(String qrData) {
    final dataMap = <String, String>{};

    // Handle both ; and & as delimiters
    final pairs = qrData.contains('&') ? qrData.split('&') : qrData.split(';');

    for (final pair in pairs) {
      // Handle both : and = as separators
      final separator = pair.contains('=') ? '=' : ':';
      final parts = pair.split(separator);

      if (parts.length == 2) {
        dataMap[parts[0].trim()] = parts[1].trim();
      }
    }

    final roomId = dataMap['roomId'] ?? dataMap['id'] ?? '';
    final roomName = dataMap['roomName'] ?? dataMap['name'] ?? '';
    final partnerId = dataMap['partnerId'] ?? dataMap['partner_id'] ?? '';

    if (roomId.isEmpty) {
      throw Exception('QR code does not contain roomId');
    }

    // Store any additional data
    dataMap.remove('roomId');
    dataMap.remove('roomName');
    dataMap.remove('id');
    dataMap.remove('name');
    dataMap.remove('partnerId');
    dataMap.remove('partner_id');

    return QRScanResult(
      roomId: roomId,
      roomName: roomName,
      partnerId: partnerId.isNotEmpty ? partnerId : null,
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
