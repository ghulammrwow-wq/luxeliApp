import 'package:intl/intl.dart';

class SpecialRequestModel {
  final String id;
  final String status;
  final DateTime requestTime;
  final String title;
  final String description;
  final String serviceType;

  SpecialRequestModel({
    required this.id,
    this.status = 'Pending',
    required this.requestTime,
    required this.title,
    required this.description,
    this.serviceType = 'Special',
  });

  String get formattedDate =>
      DateFormat('dd/MM/yyyy hh:mm a').format(requestTime);

  factory SpecialRequestModel.fromJson(Map<String, dynamic> json) {
    // Determine title with fallbacks
    String title = json['title'] ?? json['serviceType'] ?? json['type'] ?? '';
    if (title.isEmpty && json['notes'] != null) {
      title = json['notes'].toString();
    }

    // Determine description with fallbacks
    String description =
        json['description'] ?? json['notes'] ?? json['requestedFor'] ?? '';

    // Determine request time with fallbacks
    DateTime rTime;
    try {
      if (json['requestTime'] != null) {
        rTime = DateTime.parse(json['requestTime']);
      } else if (json['createdAt'] != null) {
        rTime = DateTime.parse(json['createdAt']);
      } else if (json['pickup'] != null) {
        rTime = DateTime.parse(json['pickup']);
      } else {
        rTime = DateTime.now();
      }
    } catch (e) {
      rTime = DateTime.now();
    }

    // Prioritize 4-digit integer ID fields if they exist
    final displayId =
        (json['requestNo'] ??
                json['orderId'] ??
                json['id'] ??
                json['_id'] ??
                '')
            .toString();

    return SpecialRequestModel(
      id: displayId,
      status: json['status'] ?? 'Pending',
      requestTime: rTime,
      title: title,
      description: description,
      serviceType:
          json['serviceType'] ?? (json['type'] ?? 'Special').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'requestTime': requestTime.toIso8601String(),
      'title': title,
      'notes': description,
      'serviceType': serviceType,
    };
  }
}
