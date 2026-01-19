import 'package:flutter/foundation.dart';
import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/core/constants/app_config.dart';
import 'package:luxeli_app/features/bookings/services/booking_service.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';

class BookingSettingProvider extends ChangeNotifier {
  late final BookingService _service;
  final ApiClient _apiClient;

  List<Booking> _services = [];
  bool _isLoading = false;
  String? _error;
  String? _partnerId;

  // Search & Filter State
  String _searchText = '';
  String _activeCategory = 'All';

  BookingSettingProvider(AppConfig config) : _apiClient = ApiClient(config) {
    _service = BookingService(_apiClient);
  }

  List<Booking> get services => _services;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchText => _searchText;
  String get activeCategory => _activeCategory;

  List<String> get categories {
    final cats = _services
        .map((s) => s.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    cats.sort();
    return ["All", ...cats];
  }

  // Filtered services based on search text and category
  List<Booking> get filteredServices {
    return _services.where((service) {
      final matchesSearch =
          _searchText.isEmpty ||
          service.serviceName.toLowerCase().contains(_searchText.toLowerCase());
      final matchesCategory =
          _activeCategory == 'All' || service.category == _activeCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void setAccessToken(String? token) {
    if (token != null) {
      _apiClient.setAuthToken(token);
    } else {
      _apiClient.clearAuthToken();
      _services = [];
    }
    notifyListeners();
  }

  void setPartnerId(String? id) {
    _partnerId = id;
    // Optionally fetch immediately if ID is set
    // fetchServices();
  }

  void setSearchText(String text) {
    _searchText = text;
    notifyListeners();
  }

  void setCategory(String category) {
    _activeCategory = category;
    notifyListeners();
  }

  Future<void> fetchServices([String? partnerId]) async {
    final pId = partnerId ?? _partnerId;
    if (pId == null) {
      // _error = 'Partner ID is required'; // Silent fail or log
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rawData = await _service.fetchBookingSettings(pId);

      // Adapt API response to Booking Model
      // Assuming API returns list of service objects
      _services = rawData.map((json) {
        // Map API fields to Booking model fields
        // Note: Booking model fields might not match 1:1 with Booking Settings API
        // We need to map 'name' -> 'serviceName', 'price' -> 'price', etc.

        return Booking(
          id: json['_id'] ?? '',
          serviceId: json['_id'] ?? '',
          serviceName: json['serviceName'] ?? json['name'] ?? 'Unknown Service',
          serviceImage:
              json['serviceImage'] ??
              json['image'] ??
              'https://via.placeholder.com/150',
          serviceDescription:
              json['serviceDescription'] ?? json['description'] ?? '',
          price: (json['servicePrice'] ?? json['price'] ?? 0).toDouble(),
          bookingDate: DateTime.now(), // Placeholder
          timeSlot: '', // Placeholder
          customerNotes: '',
          status: json['status'] ?? 'Available',
          category: json['category'] ?? 'All',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
