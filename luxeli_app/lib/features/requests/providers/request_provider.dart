import 'package:flutter/material.dart';
import 'package:luxeli_app/core/utils/app_logger.dart';
import '../models/request_model.dart';

class RequestProvider extends ChangeNotifier {
  List<RequestModel> _allRequests = [];
  List<RequestModel> _filteredRequests = [];
  RequestFilter _currentFilter = RequestFilter();
  bool _showFilterModal = false;

  List<RequestModel> get requests => _filteredRequests;
  RequestFilter get currentFilter => _currentFilter;
  bool get showFilterModal => _showFilterModal;
  bool get hasRequests => _allRequests.isNotEmpty;

  List<RequestModel> get todayRequests =>
      _filteredRequests.where((r) => r.isToday).toList();

  List<RequestModel> get yesterdayRequests =>
      _filteredRequests.where((r) => !r.isToday).toList();

  RequestProvider() {
    _loadMockRequests();
  }

  void _loadMockRequests() {
    _allRequests = [
      RequestModel(
        id: '15654',
        type: RequestType.housekeeping,
        status: RequestStatus.pending,
        date: DateTime(2025, 8, 15, 11, 0),
        requestTypeDetail: 'Custom cleaning',
        isToday: true,
      ),
      RequestModel(
        id: '15654',
        type: RequestType.laundry,
        status: RequestStatus.completed,
        date: DateTime(2025, 8, 15, 11, 0),
        service: 'Wash & Iron',
        itemCount: 3,
        isToday: true,
      ),
      RequestModel(
        id: '15654',
        type: RequestType.delivery,
        status: RequestStatus.completed,
        date: DateTime(2025, 8, 15, 11, 0),
        pickupLocation: 'Lunch',
        itemCount: 3,
        isToday: false,
      ),
    ];

    _filteredRequests = List.from(_allRequests);
    notifyListeners();
  }

  void setEmptyRequests() {
    _allRequests = [];
    _filteredRequests = [];
    notifyListeners();
  }

  void toggleFilterModal() {
    _showFilterModal = !_showFilterModal;
    notifyListeners();
  }

  void closeFilterModal() {
    _showFilterModal = false;
    notifyListeners();
  }

  void applyFilter(RequestFilter filter) {
    _currentFilter = filter;
    _filterRequests();
    _showFilterModal = false;
    notifyListeners();
  }

  void clearFilters() {
    _currentFilter = RequestFilter();
    _filterRequests();
    notifyListeners();
  }

  void _filterRequests() {
    _filteredRequests = _allRequests.where((request) {
      if (_currentFilter.serviceType != null &&
          request.type != _currentFilter.serviceType) {
        return false;
      }

      if (_currentFilter.status != null &&
          request.status != _currentFilter.status) {
        return false;
      }

      if (_currentFilter.date != null) {
        final filterDate = _currentFilter.date!;
        if (request.date.year != filterDate.year ||
            request.date.month != filterDate.month ||
            request.date.day != filterDate.day) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void cancelRequest(String requestId) {
    final index = _allRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      // In a real app, you would call an API here
      _allRequests.removeAt(index);
      _filterRequests();
      notifyListeners();
    }
  }

  void viewRequestDetails(String requestId) {
    // Navigate to request details screen
    AppLogger.log('View request details: $requestId');
  }
}
