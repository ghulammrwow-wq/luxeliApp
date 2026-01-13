import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';

class HousekeepingProvider with ChangeNotifier {
  final List<HousekeepingRequest> _requests = [];

  List<HousekeepingRequest> get requests => [..._requests];

  void addRequest(HousekeepingRequest request) {
    _requests.add(request);
    notifyListeners();
  }

  void updateRequestStatus(String requestId, String newStatus) {
    final index = _requests.indexWhere((req) => req.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  String? _filterStatus;
  DateTime? _filterDate;

  String? get filterStatus => _filterStatus;
  DateTime? get filterDate => _filterDate;

  void setFilters(String? status, DateTime? date) {
    _filterStatus = status;
    _filterDate = date;
    notifyListeners();
  }

  void clearFilters() {
    _filterStatus = null;
    _filterDate = null;
    notifyListeners();
  }
}
