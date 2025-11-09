import 'package:flutter/foundation.dart';

class HousekeepingRequest {
  final String id;
  final String serviceType;
  final DateTime requestTime;
  final String status; // e.g., 'Pending', 'Completed', 'Cancelled'
  final String? notes; // Added notes field
  final Map<String, int>? items; // items and their quantities for 'Items needed' requests

  HousekeepingRequest({
    required this.id,
    required this.serviceType,
    required this.requestTime,
    this.status = 'Pending',
    this.notes, // Initialize notes
    this.items,
  });

  HousekeepingRequest copyWith({
    String? id,
    String? serviceType,
    DateTime? requestTime,
    String? status,
    String? notes, // Add notes to copyWith
    Map<String, int>? items,
  }) {
    return HousekeepingRequest(
      id: id ?? this.id,
      serviceType: serviceType ?? this.serviceType,
      requestTime: requestTime ?? this.requestTime,
      status: status ?? this.status,
      notes: notes ?? this.notes, // Copy notes
      items: items ?? this.items,
    );
  }
}
