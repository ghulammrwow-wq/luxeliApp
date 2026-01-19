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
  });

  factory ActivityRequest.fromJson(Map<String, dynamic> json) {
    return ActivityRequest(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      activityId: json['activityId'] as String? ?? json['_id'] as String? ?? '',
      activityName:
          json['activityName'] as String? ??
          json['name'] as String? ??
          'Unknown Activity',
      activityImage:
          json['activityImage'] as String? ??
          json['image'] as String? ??
          'https://via.placeholder.com/150',
      activityDescription:
          json['activityDescription'] as String? ??
          json['description'] as String? ??
          '',
      price: (json['price'] as num? ?? 0).toDouble(),
      activityDate:
          DateTime.now(), // Placeholder as API might returning just date string or needs parsing logic adjustment
      timeSlot: json['timeSlot'] as String? ?? '',
      customerNotes: json['customerNotes'] as String? ?? '',
      status: json['status'] as String? ?? 'Available',
      category: json['category'] as String? ?? 'All',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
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
    };
  }
}
