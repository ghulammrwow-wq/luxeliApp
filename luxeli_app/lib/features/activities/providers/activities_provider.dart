import 'package:flutter/material.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';

class ActivitiesProvider with ChangeNotifier {
  final List<ActivityRequest> _requests = [];
  bool _isLoading = false;

  // Multi-step flow state
  int _currentStep = 1;
  ActivityRequest? _selectedActivityTemplate;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  List<ActivityRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  int get currentStep => _currentStep;
  ActivityRequest? get selectedActivityTemplate => _selectedActivityTemplate;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;

  ActivitiesProvider() {
    _loadMockRequests();
  }

  void _loadMockRequests() {
    _requests.addAll([
      ActivityRequest(
        id: 'ACT-001',
        activityId: 'yoga-1',
        activityName: 'Beach Yoga',
        activityImage: 'assets/images/onboarding/activity1.jpg',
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
        activityImage: 'assets/images/onboarding/activity2.jpg',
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
