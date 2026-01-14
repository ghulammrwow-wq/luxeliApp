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
    return SpecialRequestModel(
      id: json['id']?.toString() ?? '',
      status: json['status'] ?? 'Pending',
      requestTime: DateTime.parse(
        json['requestTime'] ?? DateTime.now().toIso8601String(),
      ),
      title: json['title'] ?? '',
      description: json['notes'] ?? json['description'] ?? '',
      serviceType: json['serviceType'] ?? 'Special',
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
