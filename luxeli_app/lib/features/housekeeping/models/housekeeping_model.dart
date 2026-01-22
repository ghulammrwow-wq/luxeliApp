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

  final String? cleaningType; // Added for specific cleaning categories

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
    this.cleaningType,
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
      cleaningType: cleaningType ?? this.cleaningType,
    );
  }

  Map<String, dynamic> toJson() {
    // Map serviceType to backend's expected 'type' enum values
    String backendType = serviceType.toLowerCase();
    if (backendType.contains('room') ||
        backendType.contains('refresh') ||
        backendType.contains('clean')) {
      backendType = 'custom cleaning';
    } else if (backendType.contains('item')) {
      backendType = 'item needed';
    }

    // Map cleaningType to backend's expected enum values
    String cType = (cleaningType ?? serviceType).toLowerCase();
    if (cType.contains('full')) {
      cType = 'full room';
    } else if (cType.contains('refresh')) {
      cType = 'quick refresh';
    } else {
      cType = 'custom';
    }

    return {
      'type': backendType,
      'serviceType': serviceType,
      'cleaningType': cType,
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
    // Determine service type with fallbacks for Specials (title) and Laundry (services list)
    String sType =
        json['serviceType'] ?? json['type'] ?? json['cleaningType'] ?? '';
    if (sType.isEmpty) {
      if (json['title'] != null) {
        sType = json['title'];
      } else if (json['services'] is List) {
        final services = json['services'] as List;
        sType = services.map((s) => s['name'] ?? s['title'] ?? '').join(', ');
      }
    }

    // Determine request time with fallbacks for Laundry (pickup)
    DateTime rTime;
    if (json['requestTime'] != null) {
      rTime = DateTime.parse(json['requestTime']);
    } else if (json['pickup'] != null) {
      rTime = DateTime.parse(json['pickup']);
    } else if (json['createdAt'] != null) {
      rTime = DateTime.parse(json['createdAt']);
    } else {
      rTime = DateTime.now();
    }

    return HousekeepingRequest(
      id: json['_id'] ?? json['id'] ?? '',
      serviceType: sType,
      requestTime: rTime,
      status: json['status'] ?? 'New',
      notes: json['notes'] ?? json['requestedFor'] ?? json['description'],
      roomId: json['roomId'],
      partnerId: json['partnerId'],
      roomName: json['roomName'],
      guestName: json['guestName'],
      guestPhone: json['guestPhone'],
      cleaningType: json['cleaningType'],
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
