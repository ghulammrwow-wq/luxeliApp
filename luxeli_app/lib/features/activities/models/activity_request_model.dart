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
    required this.createdAt,
    required this.updatedAt,
  });

  factory ActivityRequest.fromJson(Map<String, dynamic> json) {
    return ActivityRequest(
      id: json['id'] as String,
      activityId: json['activityId'] as String,
      activityName: json['activityName'] as String,
      activityImage: json['activityImage'] as String,
      activityDescription: json['activityDescription'] as String,
      price: (json['price'] as num).toDouble(),
      activityDate: DateTime.parse(json['activityDate'] as String),
      timeSlot: json['timeSlot'] as String,
      customerNotes: json['customerNotes'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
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
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
