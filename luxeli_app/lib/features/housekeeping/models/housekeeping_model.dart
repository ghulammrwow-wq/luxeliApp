class HousekeepingRequest {
  final String id;
  final String serviceType;
  final DateTime requestTime;
  final String status; // e.g., 'Pending', 'Completed', 'Cancelled'
  final String? notes; // Added notes field
  final String? roomId; // Added roomId
  final String? partnerId; // Added partnerId
  final String? roomName; // Added roomName
  final String? guestName; // Added guestName
  final String? guestPhone; // Added guestPhone
  final Map<String, int>?
  items; // items and their quantities for 'Items needed' requests

  HousekeepingRequest({
    required this.id,
    required this.serviceType,
    required this.requestTime,
    this.status = 'New',
    this.notes, // Initialize notes
    this.roomId,
    this.partnerId,
    this.roomName,
    this.guestName,
    this.guestPhone,
    this.items,
  });

  HousekeepingRequest copyWith({
    String? id,
    String? serviceType,
    DateTime? requestTime,
    String? status,
    String? notes, // Add notes to copyWith
    String? roomId,
    String? partnerId,
    String? roomName,
    String? guestName,
    String? guestPhone,
    Map<String, int>? items,
  }) {
    return HousekeepingRequest(
      id: id ?? this.id,
      serviceType: serviceType ?? this.serviceType,
      requestTime: requestTime ?? this.requestTime,
      status: status ?? this.status,
      notes: notes ?? this.notes, // Copy notes
      roomId: roomId ?? this.roomId,
      partnerId: partnerId ?? this.partnerId,
      roomName: roomName ?? this.roomName,
      guestName: guestName ?? this.guestName,
      guestPhone: guestPhone ?? this.guestPhone,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    // Map serviceType to backend's expected 'type' enum values
    String backendType = serviceType;
    final lowerType = serviceType.toLowerCase();
    if (lowerType.contains('room') ||
        lowerType.contains('refresh') ||
        lowerType.contains('clean')) {
      backendType = 'custom cleaning';
    } else if (lowerType.contains('item')) {
      backendType = 'item needed';
    }

    return {
      'type': backendType,
      'serviceType': serviceType,
      'cleaningType':
          serviceType, // Added for backend compatibility with custom cleaning
      'requestedFor': notes ?? 'Requested service',
      'requestTime': requestTime.toIso8601String(),
      'status': status,
      'notes': notes,
      'roomId': roomId,
      'partnerId': partnerId,
      'roomName': roomName,
      'guestName': guestName,
      'guestPhone': guestPhone,
      'items': items,
    };
  }

  factory HousekeepingRequest.fromJson(Map<String, dynamic> json) {
    return HousekeepingRequest(
      id:
          json['_id'] ??
          json['id'] ??
          '', // Handle _id from typical Mongolike DBs
      serviceType:
          json['serviceType'] ?? json['type'] ?? json['cleaningType'] ?? '',
      requestTime: json['requestTime'] != null
          ? DateTime.parse(json['requestTime'])
          : (json['createdAt'] != null
                ? DateTime.parse(json['createdAt'])
                : DateTime.now()),
      status: json['status'] ?? 'New',
      notes: json['notes'] ?? json['requestedFor'],
      roomId: json['roomId'],
      partnerId: json['partnerId'],
      roomName: json['roomName'],
      guestName: json['guestName'],
      guestPhone: json['guestPhone'],
      items: json['items'] != null
          ? (json['items'] is Map
                ? Map<String, int>.from(json['items'])
                : (json['items'] is List
                      ? {
                          for (var item in json['items'])
                            if (item is Map)
                              item['id']?.toString() ??
                                  item['_id']?.toString() ??
                                  'unknown': item['quantity'] is int
                                  ? item['quantity']
                                  : int.tryParse(
                                          item['quantity']?.toString() ?? '1',
                                        ) ??
                                        1,
                        }
                      : null))
          : null,
    );
  }
}

class HousekeepingItem {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String? description;

  HousekeepingItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    this.description,
  });

  factory HousekeepingItem.fromJson(Map<String, dynamic> json) {
    return HousekeepingItem(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? json['name'] ?? 'Unknown Item',
      category: json['category'] ?? 'Other',
      imageUrl:
          json['imageUrl'] ??
          json['image'] ??
          'https://via.placeholder.com/150',
      description: json['description'],
    );
  }
}
