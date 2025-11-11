class ScanResult {
  final String id;
  final String status;
  final String userName;
  final String roomNumber;
  final String checkIn;
  final String checkOut;
  final bool isAssigned;

  ScanResult({
    required this.id,
    required this.status,
    required this.userName,
    required this.roomNumber,
    required this.checkIn,
    required this.checkOut,
    required this.isAssigned,
  });
  factory ScanResult.fromQrData(String qrData) {
    try {
      if (qrData.startsWith('{') && qrData.endsWith('}')) {
        final cleanData = qrData.trim();
        final dataMap = _parseJsonString(cleanData);
        final hasRequiredFields =
            dataMap.containsKey('roomNumber') &&
            dataMap.containsKey('checkIn') &&
            dataMap.containsKey('checkOut');
        return ScanResult(
          id: dataMap['id'] ?? 'SCANNED_DATA',
          status: hasRequiredFields ? 'assigned' : 'incomplete',
          userName: dataMap['userName'] ?? 'Guest',
          roomNumber: dataMap['roomNumber'] ?? 'Unknown',
          checkIn: dataMap['checkIn'] ?? 'Unknown',
          checkOut: dataMap['checkOut'] ?? 'Unknown',
          isAssigned: hasRequiredFields,
        );
      } else {
        return ScanResult._fromKeyValueString(qrData);
      }
    } catch (e) {
      return ScanResult(
        id: 'PARSE_ERROR',
        status: 'error',
        userName: 'Parse Error',
        roomNumber: 'N/A',
        checkIn: 'N/A',
        checkOut: 'N/A',
        isAssigned: false,
      );
    }
  }

  static Map<String, String> _parseJsonString(String json) {
    final result = <String, String>{};
    final content = json.substring(1, json.length - 1);
    final pairs = content.split('","');
    for (final pair in pairs) {
      final cleanPair = pair.replaceAll('"', '');
      final parts = cleanPair.split(':');
      if (parts.length == 2) {
        result[parts[0]] = parts[1];
      }
    }
    return result;
  }

  factory ScanResult._fromKeyValueString(String qrData) {
    final dataMap = <String, String>{};
    final pairs = qrData.split(';');
    for (final pair in pairs) {
      final parts = pair.split(':');
      if (parts.length == 2) {
        dataMap[parts[0].trim()] = parts[1].trim();
      }
    }
    final status = dataMap['status'] ?? 'unassigned';
    final isAssigned = status.toLowerCase() == 'assigned';

    return ScanResult(
      id: dataMap['id'] ?? 'Unknown',
      status: status,
      userName: dataMap['name'] ?? 'Unknown Guest',
      roomNumber: dataMap['room'] ?? 'Unknown',
      checkIn: dataMap['checkin'] ?? 'Unknown',
      checkOut: dataMap['checkout'] ?? 'Unknown',
      isAssigned: isAssigned,
    );
  }
  factory ScanResult.error(String errorMessage) {
    return ScanResult(
      id: 'ERROR',
      status: 'error',
      userName: 'Scan Failed',
      roomNumber: 'N/A',
      checkIn: 'N/A',
      checkOut: 'N/A',
      isAssigned: false,
    );
  }

  factory ScanResult.unassigned(String id) {
    return ScanResult(
      id: id,
      status: 'unassigned',
      userName: 'Unassigned Room',
      roomNumber: 'N/A',
      checkIn: 'N/A',
      checkOut: 'N/A',
      isAssigned: false,
    );
  }
}
