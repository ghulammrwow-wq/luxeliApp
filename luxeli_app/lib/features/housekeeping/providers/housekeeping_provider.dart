import 'package:flutter/foundation.dart';
import 'package:luxeli_app/features/housekeeping/models/cleaning_request.dart';
import 'package:luxeli_app/features/requests/models/request_model.dart';

class HousekeepingProvider with ChangeNotifier {
  final List<CleaningRequest> _requests = [];

  // Dialog visibility states
  bool _isAddRequestDialogVisible = false;
  bool _isFilterDialogVisible = false;

  // Filter properties
  RequestStatus _filterStatus = RequestStatus.pending;
  DateTime? _filterDate;

  List<CleaningRequest> get requests => _requests;

  bool get hasRequests => _requests.isNotEmpty;

  // Dialog visibility getters
  bool get isAddRequestDialogVisible => _isAddRequestDialogVisible;
  bool get isFilterDialogVisible => _isFilterDialogVisible;

  // Filter getters
  RequestStatus get filterStatus => _filterStatus;
  DateTime? get filterDate => _filterDate;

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

  // Dialog visibility methods
  void showAddRequestDialog() {
    _isAddRequestDialogVisible = true;
    notifyListeners();
  }

  void hideAddRequestDialog() {
    _isAddRequestDialogVisible = false;
    notifyListeners();
  }

  void showFilterDialog() {
    _isFilterDialogVisible = true;
    notifyListeners();
  }

  void hideFilterDialog() {
    _isFilterDialogVisible = false;
    notifyListeners();
  }

  // Filter methods
  void setFilterStatus(RequestStatus status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setFilterDate(DateTime? date) {
    _filterDate = date;
    notifyListeners();
  }
}
