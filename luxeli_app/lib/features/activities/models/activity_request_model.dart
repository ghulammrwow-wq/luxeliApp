class ActivityRequest {
  final String id;
  final String activityId;
  final String activityName;
  final String activityImage;
  final String activityDescription;
  final double price;
  final DateTime activityDate;
  final String timeSlot;
  final String customerNotes;
  final String status;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Fields required by backend for submission
  final String? roomName;
  final String? residentName;
  final String? service;

  ActivityRequest({
    required this.id,
    required this.activityId,
    required this.activityName,
    required this.activityImage,
    required this.activityDescription,
    required this.price,
    required this.activityDate,
    required this.timeSlot,
    required this.customerNotes,
    required this.status,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.roomName,
    this.residentName,
    this.service,
  });

  factory ActivityRequest.fromJson(Map<String, dynamic> json) {
    final activityJson = (json['activity'] is Map)
        ? json['activity']
        : (json['serviceDetails'] is Map ? json['serviceDetails'] : {});

    return ActivityRequest(
      id:
          (json['requestNo'] ??
                  json['orderId'] ??
                  json['requestId'] ??
                  json['activityRequestId'] ??
                  json['id'] ??
                  json['_id'] ??
                  '')
              .toString(),
      activityId:
          (json['activityId'] ??
                  activityJson['id'] ??
                  activityJson['_id'] ??
                  json['id'] ??
                  json['_id'] ??
                  '')
              .toString(),
      activityName:
          (json['activityName'] ??
                  json['name'] ??
                  json['service'] ??
                  activityJson['name'] ??
                  activityJson['title'] ??
                  '')
              .toString(),
      activityImage:
          (json['activityImage'] ??
                  json['image'] ??
                  json['imageUrl'] ??
                  json['activityImg'] ??
                  json['activity_image'] ??
                  activityJson['image'] ??
                  activityJson['imageUrl'] ??
                  'https://via.placeholder.com/150')
              .toString(),
      activityDescription:
          (json['activityDescription'] ??
                  json['description'] ??
                  activityJson['description'] ??
                  '')
              .toString(),
      price:
          (json['price'] ??
                  json['servicePrice'] ??
                  activityJson['price'] ??
                  activityJson['servicePrice'] ??
                  0)
              .toDouble(),
      activityDate: json['activityDate'] != null
          ? DateTime.parse(json['activityDate'])
          : (json['date'] != null
                ? DateTime.parse(json['date'])
                : DateTime.now()),
      timeSlot: (json['timeSlot'] ?? json['time'] ?? '').toString(),
      customerNotes: (json['customerNotes'] ?? json['notes'] ?? '').toString(),
      status: (json['status'] ?? 'new').toString(),
      category: (json['category'] ?? activityJson['category'] ?? 'All')
          .toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      roomName: json['roomName'],
      residentName:
          json['residentName'] ??
          json['name'] ??
          json['guestName'] ??
          json['residentialName'],
      service:
          json['service'] ??
          json['activityName'] ??
          json['name'] ??
          activityJson['name'] ??
          activityJson['title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activityId': activityId,
      'activityName': activityName,
      'activityImage': activityImage,
      'activityDescription': activityDescription,
      'price': price,
      'activityDate': activityDate.toIso8601String(),
      'timeSlot': timeSlot,
      'customerNotes': customerNotes,
      'status': status,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'roomName': roomName,
      'residentName': residentName,
      'service': service ?? activityName,
    };
  }
}
