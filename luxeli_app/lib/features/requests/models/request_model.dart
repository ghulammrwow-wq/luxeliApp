enum RequestStatus { pending, completed, cancelled }

enum RequestType { housekeeping, laundry, delivery, roomService, maintenance }

class RequestModel {
  final String id;
  final RequestType type;
  final RequestStatus status;
  final DateTime date;
  final String? requestTypeDetail;
  final String? service;
  final int? itemCount;
  final String? pickupLocation;
  final bool isToday;

  RequestModel({
    required this.id,
    required this.type,
    required this.status,
    required this.date,
    this.requestTypeDetail,
    this.service,
    this.itemCount,
    this.pickupLocation,
    this.isToday = false,
  });

  String get statusText {
    switch (status) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.completed:
        return 'Completed';
      case RequestStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get typeText {
    switch (type) {
      case RequestType.housekeeping:
        return 'Housekeeping';
      case RequestType.laundry:
        return 'Laundry';
      case RequestType.delivery:
        return 'Delivery';
      case RequestType.roomService:
        return 'Room Service';
      case RequestType.maintenance:
        return 'Maintenance';
    }
  }

  String get iconPath {
    switch (type) {
      case RequestType.housekeeping:
        return 'assets/icons/housekeeping.svg';
      case RequestType.laundry:
        return 'assets/icons/laundry.svg';
      case RequestType.delivery:
        return 'assets/icons/delivery.svg';
      case RequestType.roomService:
        return 'assets/icons/room_service.svg';
      case RequestType.maintenance:
        return 'assets/icons/maintenance.svg';
    }
  }
}

class RequestFilter {
  final RequestType? serviceType;
  final RequestStatus? status;
  final DateTime? date;

  RequestFilter({this.serviceType, this.status, this.date});

  RequestFilter copyWith({
    RequestType? serviceType,
    RequestStatus? status,
    DateTime? date,
    bool clearService = false,
    bool clearStatus = false,
    bool clearDate = false,
  }) {
    return RequestFilter(
      serviceType: clearService ? null : (serviceType ?? this.serviceType),
      status: clearStatus ? null : (status ?? this.status),
      date: clearDate ? null : (date ?? this.date),
    );
  }

  bool get hasFilters => serviceType != null || status != null || date != null;
}
