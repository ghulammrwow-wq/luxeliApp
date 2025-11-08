import 'package:luxeli_app/features/requests/models/request_model.dart';

class CleaningRequest {
  final String id;
  final RequestType type;
  final String title;
  final String description;
  final DateTime date;
  final String status;
  final List<String> itemsNeeded;

  CleaningRequest({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    required this.itemsNeeded,
  });

  CleaningRequest copyWith({
    String? id,
    RequestType? type,
    String? title,
    String? description,
    DateTime? date,
    String? status,
    List<String>? itemsNeeded,
  }) {
    return CleaningRequest(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      status: status ?? this.status,
      itemsNeeded: itemsNeeded ?? this.itemsNeeded,
    );
  }
}
