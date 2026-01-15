import 'package:flutter/material.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';

class ActivitiesProvider with ChangeNotifier {
  final List<ActivityRequest> _requests = [];
  bool _isLoading = false;
  bool _isInitialized = false;

  // Multi-step flow state
  int _currentStep = 1;
  ActivityRequest? _selectedActivityTemplate;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // UI State
  bool _isSearchVisible = false;
  String _selectedCategory = "All";
  String _searchText = "";
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;

  final List<String> categories = ["All", "Sports", "Relax", "Culture", "Kids"];

  List<ActivityRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  int get currentStep => _currentStep;
  ActivityRequest? get selectedActivityTemplate => _selectedActivityTemplate;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  bool get isSearchVisible => _isSearchVisible;
  String get selectedCategory => _selectedCategory;
  String get searchText => _searchText;
  bool get isRequestInfoExpanded => _isRequestInfoExpanded;
  bool get isServiceDetailsExpanded => _isServiceDetailsExpanded;

  ActivitiesProvider();

  Future<void> fetchRequests() async {
    if (_isInitialized) return;
    _isLoading = true;
    notifyListeners();

    // Mock delay
    await Future.delayed(const Duration(milliseconds: 500));
    _loadMockRequests();

    _isInitialized = true;
    _isLoading = false;
    notifyListeners();
  }

  void _loadMockRequests() {
    if (_requests.isNotEmpty) return;
    _requests.addAll([
      ActivityRequest(
        id: 'ACT-001',
        activityId: 'yoga-1',
        activityName: 'Beach Yoga',
        activityImage:
            'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&w=800',
        activityDescription:
            'Start your day with a peaceful yoga session by the sea.',
        price: 25.0,
        activityDate: DateTime.now(),
        timeSlot: '08:00 AM',
        customerNotes: 'Looking forward to it!',
        status: 'Confirmed',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ActivityRequest(
        id: 'ACT-002',
        activityId: 'tour-1',
        activityName: 'City Heritage Tour',
        activityImage:
            'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&w=800',
        activityDescription:
            'Discover the rich history and culture of the city.',
        price: 45.0,
        activityDate: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '10:00 AM',
        customerNotes: '',
        status: 'Pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ]);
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
    _selectedCategory = "All";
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
    _selectedCategory = category;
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
