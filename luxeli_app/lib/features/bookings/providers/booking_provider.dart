import 'package:flutter/material.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';
// import 'package:dio/dio.dart';
// import 'package:luxeli_app/core/constants/api_endpoints.dart';

class BookingProvider extends ChangeNotifier {
  final List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;
  String? _accessToken;

  // Multi-step flow state
  int _currentStep = 1;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Booking? _selectedBookingTemplate; // To hold the service being booked

  // UI State
  bool _isSearchVisible = false;
  String _searchText = "";
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;

  // Getters
  List<Booking> get bookings => [..._bookings];
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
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
    _accessToken = token;
    debugPrint('Booking token set: $_accessToken');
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

  // Fetch bookings (frontend only example data for now)
  Future<void> fetchBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // In a real app, you would use _dio to fetch data
      // For now, we'll use mock data
      await Future.delayed(const Duration(milliseconds: 500));

      _bookings.clear();
      _bookings.add(
        Booking(
          id: 'BK-9921',
          serviceId: 'serv-1',
          serviceName: 'Spa & Wellness',
          serviceImage:
              'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?auto=format&w=800',
          serviceDescription:
              'Relax and rejuvenate with our signature massage.',
          price: 20.0,
          bookingDate: DateTime(2025, 8, 20),
          timeSlot: '10:00 AM',
          customerNotes: 'Qorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit int',
          status: 'Confirmed',
          category: 'Spa',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      _isInitialized = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBooking(Booking booking) async {
    // Optimistic update
    _bookings.insert(0, booking);
    notifyListeners();

    try {
      // Logic for backend call would go here
      await Future.delayed(const Duration(milliseconds: 800));
    } catch (e) {
      _bookings.remove(booking);
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
