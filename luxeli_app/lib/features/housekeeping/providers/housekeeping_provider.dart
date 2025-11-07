import 'package:flutter/foundation.dart';
import 'package:luxeli_app/features/housekeeping/models/cleaning_request.dart';

class HousekeepingProvider with ChangeNotifier {
  List<CleaningRequest> _requests = [];

  List<CleaningRequest> get requests => _requests;

  bool get hasRequests => _requests.isNotEmpty;

  void addRequest(CleaningRequest request) {
    _requests.add(request);
    notifyListeners();
  }

  void updateRequest(String id, CleaningRequest updatedRequest) {
    final index = _requests.indexWhere((request) => request.id == id);
    if (index != -1) {
      _requests[index] = updatedRequest;
      notifyListeners();
    }
  }

  void deleteRequest(String id) {
    _requests.removeWhere((request) => request.id == id);
    notifyListeners();
  }
}
