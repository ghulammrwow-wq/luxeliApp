import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_config.dart';
import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';
import 'package:luxeli_app/features/activities/services/activity_service.dart';

class ActivitiesProvider with ChangeNotifier {
  late final ActivityService _service;
  final ApiClient _apiClient;

  List<ActivityRequest> _requests = [];
  List<ActivityRequest> _availableActivities = [];
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;
  String? _partnerId;

  // Multi-step flow state
  int _currentStep = 1;
  ActivityRequest? _selectedActivityTemplate;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // UI State
  bool _isSearchVisible = false;
  String _activeCategory = "All"; // Renamed to match BookingProvider pattern
  String _searchText = "";
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;

  ActivitiesProvider(AppConfig config) : this._(ApiClient(config));

  ActivitiesProvider._(this._apiClient)
    : _service = ActivityService(_apiClient);

  List<ActivityRequest> get requests => _requests;
  List<ActivityRequest> get availableActivities => _availableActivities;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get error => _error;
  String? get partnerId => _partnerId;

  int get currentStep => _currentStep;
  ActivityRequest? get selectedActivityTemplate => _selectedActivityTemplate;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;

  bool get isSearchVisible => _isSearchVisible;
  String get activeCategory => _activeCategory;
  String get searchText => _searchText;
  bool get isRequestInfoExpanded => _isRequestInfoExpanded;
  bool get isServiceDetailsExpanded => _isServiceDetailsExpanded;

  List<String> get categories {
    final cats = _availableActivities
        .map((s) => s.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    cats.sort();
    return ["All", ...cats];
  }

  List<ActivityRequest> get filteredActivities {
    return _availableActivities.where((activity) {
      final matchesSearch =
          _searchText.isEmpty ||
          activity.activityName.toLowerCase().contains(
            _searchText.toLowerCase(),
          );
      final matchesCategory =
          _activeCategory == 'All' || activity.category == _activeCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void setAccessToken(String? token) {
    if (token != null) {
      _apiClient.setAuthToken(token);
    } else {
      _apiClient.clearAuthToken();
      _requests = [];
      _availableActivities = [];
    }
    notifyListeners();
  }

  void setPartnerId(String? id) {
    _partnerId = id;
    notifyListeners();
  }

  Future<void> fetchAvailableActivities([String? partnerId]) async {
    final pId = partnerId ?? _partnerId;
    if (pId == null) {
      // API call requires partner ID, but we won't error out, just return
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rawData = await _service.fetchActivityRequests(pId);

      _availableActivities = rawData.map((json) {
        return ActivityRequest.fromJson(json);
      }).toList();

      _isInitialized = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRequests() async {
    // Placeholder for fetching user history
  }

  void nextStep() {
    if (_currentStep < 2) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 1) {
      _currentStep--;
      notifyListeners();
    }
  }

  void selectActivityTemplate(ActivityRequest template) {
    _selectedActivityTemplate = template;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setTime(TimeOfDay time) {
    _selectedTime = time;
    notifyListeners();
  }

  void resetFlow() {
    _currentStep = 1;
    _selectedActivityTemplate = null;
    _selectedDate = null;
    _selectedTime = null;
    _isSearchVisible = false;
    _activeCategory = "All";
    _searchText = "";
    _isRequestInfoExpanded = true;
    _isServiceDetailsExpanded = true;
    notifyListeners();
  }

  void toggleSearch() {
    _isSearchVisible = !_isSearchVisible;
    if (!_isSearchVisible) {
      _searchText = "";
    }
    notifyListeners();
  }

  void setSearchText(String text) {
    _searchText = text;
    notifyListeners();
  }

  void setCategory(String category) {
    _activeCategory = category;
    notifyListeners();
  }

  void toggleRequestInfo() {
    _isRequestInfoExpanded = !_isRequestInfoExpanded;
    notifyListeners();
  }

  void toggleServiceDetails() {
    _isServiceDetailsExpanded = !_isServiceDetailsExpanded;
    notifyListeners();
  }

  Future<void> addRequest(ActivityRequest request) async {
    _isLoading = true;
    notifyListeners();

    // Mock API delay
    await Future.delayed(const Duration(seconds: 1));
    _requests.insert(0, request);

    _isLoading = false;
    resetFlow();
    notifyListeners();
  }
}
