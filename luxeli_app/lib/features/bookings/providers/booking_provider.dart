import 'package:flutter/material.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_config.dart';

class BookingProvider extends ChangeNotifier {
  final List<Booking> _bookings = [];
  late final ApiClient _apiClient;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  // Multi-step flow state
  int _currentStep = 1;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Booking? _selectedBookingTemplate;

  // UI State
  bool _isSearchVisible = false;
  String _searchText = "";
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;
  String? _partnerId;

  BookingProvider(AppConfig config) : _apiClient = ApiClient(config);

  // Getters
  List<Booking> get bookings => [..._bookings];
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
  String? get partnerId => _partnerId;

  void setPartnerId(String? id) {
    _partnerId = id;
    notifyListeners();
  }

  int get currentStep => _currentStep;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  Booking? get selectedBookingTemplate => _selectedBookingTemplate;
  bool get isSearchVisible => _isSearchVisible;
  String get searchText => _searchText;
  bool get isRequestInfoExpanded => _isRequestInfoExpanded;
  bool get isServiceDetailsExpanded => _isServiceDetailsExpanded;

  void setCurrentStep(int step) {
    _currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < 2) {
      _currentStep++;
      notifyListeners();
    }
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setAccessToken(String? token) {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    notifyListeners();
  }

  void setTime(TimeOfDay time) {
    _selectedTime = time;
    notifyListeners();
  }

  void setSelectedBookingTemplate(Booking booking) {
    _selectedBookingTemplate = booking;
    notifyListeners();
  }

  void resetFlow() {
    _currentStep = 1;
    _selectedDate = null;
    _selectedTime = null;
    _selectedBookingTemplate = null;
    _isSearchVisible = false;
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

  void toggleRequestInfo() {
    _isRequestInfoExpanded = !_isRequestInfoExpanded;
    notifyListeners();
  }

  void toggleServiceDetails() {
    _isServiceDetailsExpanded = !_isServiceDetailsExpanded;
    notifyListeners();
  }

  Future<void> fetchBookings() async {
    // Currently no specific endpoint for booking history identified
    // Keeping it empty to avoid 400 errors
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addBooking(Booking booking) async {
    _isLoading = true;
    notifyListeners();

    try {
      final payload = booking.toJson(partnerId: _partnerId);
      final resp = await _apiClient.post(
        ApiEndpoints.bookingInternRequests,
        body: payload,
      );

      if (!resp.success) {
        throw Exception(resp.error ?? 'Failed to submit booking');
      }

      await fetchBookings();
      resetFlow();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
