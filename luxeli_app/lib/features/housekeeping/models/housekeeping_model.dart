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
    this.status = 'new',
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
      cleaningType: cleaningType ?? cleaningType,
    );
  }

  Map<String, dynamic> toJson() {
    String type = serviceType.toLowerCase().trim();

    if (type == 'laundry') {
      int totalPiece = 0;
      List<String> serviceList = [];
      if (items != null) {
        serviceList = items!.keys.map((s) {
          final normalized = s.toLowerCase().replaceAll(' ', '');
          if (normalized == 'wash&iron') return 'wash&iron';
          if (normalized == 'drycleaning') return 'dry cleaning';
          if (normalized == 'other') return 'others';
          return normalized;
        }).toList();
        totalPiece = items!.values.fold(0, (sum, q) => sum + q);
      }

      String? priority;
      if (notes != null && notes!.contains('Priority:')) {
        final match = RegExp(r'Priority:\s*([^,]+)').firstMatch(notes!);
        final pValue = match?.group(1)?.toLowerCase().trim();
        if (pValue == 'urgent' || pValue == 'high') {
          priority = 'urgent';
        } else if (pValue == 'normal') {
          priority = 'medium';
        } else if (pValue == 'low') {
          priority = 'low';
        }
      }

      return {
        'service': 'laundry',
        'roomName': roomName ?? 'luxury room',
        'residentialName': guestName ?? 'ibraheem',
        'services': serviceList,
        'piece': totalPiece,
        'pickup': requestTime.toIso8601String(),
        'status': status,
        'priority': priority ?? 'medium',
        'notes': notes,
        'partnerId': partnerId,
      };
    }

    // Map serviceType to backend's expected 'type' enum values
    String backendType = type;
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
      'items': items != null
          ? items!.entries
                .map((e) => {'id': e.key, 'quantity': e.value})
                .toList()
          : null,
    };
  }

  factory HousekeepingRequest.fromJson(Map<String, dynamic> json) {
    // Determine service type with fallbacks for Specials (title) and Laundry (services list)
    String sType =
        (json['serviceType'] ??
                json['type'] ??
                json['service'] ??
                json['cleaningType'] ??
                '')
            .toString();
    if (sType.isEmpty || sType.toLowerCase() == 'null') {
      if (json['title'] != null) {
        sType = json['title'];
      } else if (json['services'] is List) {
        final services = json['services'] as List;
        sType = services
            .map((s) {
              if (s is Map) return s['name'] ?? s['title'] ?? s['label'] ?? '';
              return s.toString();
            })
            .where((s) => s.isNotEmpty)
            .join(', ');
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

    // Map items
    Map<String, int>? mappedItems;
    if (json['items'] != null) {
      if (json['items'] is Map) {
        mappedItems = Map<String, int>.from(json['items']);
      } else if (json['items'] is List) {
        mappedItems = {
          for (var item in json['items'])
            if (item is Map)
              item['id']?.toString() ??
                  item['name']?.toString() ??
                  item['_id']?.toString() ??
                  'unknown': item['quantity'] is int
                  ? item['quantity']
                  : int.tryParse(item['quantity']?.toString() ?? '1') ?? 1,
        };
      }
    }

    // Fallback for Laundry services list
    if ((mappedItems == null || mappedItems.isEmpty) &&
        json['services'] is List) {
      final services = json['services'] as List;
      final piece = json['piece'] ?? 1;
      mappedItems = {
        for (var s in services)
          s.toString(): piece is int
              ? piece
              : int.tryParse(piece.toString()) ?? 1,
      };
    }

    return HousekeepingRequest(
      id:
          (json['requestNo'] ??
                  json['orderId'] ??
                  json['requestId'] ??
                  json['id'] ??
                  json['_id'] ??
                  '')
              .toString(),
      serviceType: sType,
      requestTime: rTime,
      status: json['status'] ?? 'new',
      notes: json['notes'] ?? json['requestedFor'] ?? json['description'],
      roomId: json['roomId'],
      partnerId: json['partnerId'],
      roomName: json['roomName'] ?? json['room'],
      guestName:
          json['guestName'] ??
          json['residentialName'] ??
          json['name'] ??
          json['fullName'],
      guestPhone: json['guestPhone'],
      cleaningType: json['cleaningType'],
      items: mappedItems,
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
