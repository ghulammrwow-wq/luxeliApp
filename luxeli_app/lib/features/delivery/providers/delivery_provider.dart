import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_config.dart';
import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';
import 'package:luxeli_app/features/delivery/services/delivery_service.dart';

class DeliveryProvider with ChangeNotifier {
  late final DeliveryService _service;
  final ApiClient _apiClient;

  List<DeliveryRequest> _requests = [];
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;
  String? _partnerId;

  // Restaurants list - dynamically fetched
  List<Map<String, String>> _restaurants = [];

  List<DeliveryItem> _availableItems = [];

  // Cart & Flow state
  final Map<String, CartItem> _cart = {};
  String? _selectedRestaurantId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _currentStep = 1;

  // UI State
  bool _isSearchVisible = false;
  String _activeCategory = "All";
  String _searchText = "";
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;

  DeliveryProvider(AppConfig config) : _apiClient = ApiClient(config) {
    _service = DeliveryService(_apiClient);
  }

  // Getters
  List<DeliveryRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get error => _error;
  String? get partnerId => _partnerId;

  List<DeliveryItem> get availableItems => _availableItems;
  Map<String, CartItem> get cart => _cart;
  String? get selectedRestaurantId => _selectedRestaurantId;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  int get currentStep => _currentStep;

  bool get isSearchVisible => _isSearchVisible;
  String get activeCategory => _activeCategory;
  String get searchText => _searchText;
  bool get isRequestInfoExpanded => _isRequestInfoExpanded;
  bool get isServiceDetailsExpanded => _isServiceDetailsExpanded;

  List<Map<String, String>> get restaurants {
    if (_restaurants.isEmpty) {
      return [];
    }
    return _restaurants;
  }

  List<String> get categories {
    if (_availableItems.isEmpty) return ["All"];

    final cats = _availableItems
        .map((s) => s.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    cats.sort();
    return ["All", ...cats];
  }

  List<DeliveryItem> get filteredItems {
    return _availableItems.where((item) {
      final matchesSearch =
          _searchText.isEmpty ||
          item.name.toLowerCase().contains(_searchText.toLowerCase());
      final matchesCategory =
          _activeCategory == 'All' || item.category == _activeCategory;
      final matchesRestaurant =
          _selectedRestaurantId == null ||
          item.restaurantId == _selectedRestaurantId;

      return matchesSearch && matchesCategory && matchesRestaurant;
    }).toList();
  }

  void setAccessToken(String? token) {
    if (token != null) {
      _apiClient.setAuthToken(token);
    } else {
      _apiClient.clearAuthToken();
      _requests = [];
      _availableItems = [];
      _restaurants = [];
    }
    notifyListeners();
  }

  void setPartnerId(String? id) {
    _partnerId = id;
    notifyListeners();
  }

  Future<void> fetchDeliveryRequests([String? partnerId]) async {
    final pId = partnerId ?? _partnerId;
    if (pId == null) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rawData = await _service.fetchDeliveryRequests(pId);

      if (rawData is List && rawData.isNotEmpty) {
        final firstItem = rawData.first;
        if (firstItem is Map && firstItem.containsKey('restaurantName')) {
          // It's a list of restaurants
          _restaurants = rawData.map<Map<String, String>>((json) {
            return {
              "id": json['_id']?.toString() ?? json['id']?.toString() ?? '',
              "name": json['restaurantName']?.toString() ?? 'Unknown',
              "image": json['restaurantImage']?.toString() ?? '',
            };
          }).toList();

          if (_restaurants.isNotEmpty && _selectedRestaurantId == null) {
            _selectedRestaurantId = _restaurants.first['id'];
          }
        } else {
          // Fallback: Assume it's items
          try {
            _availableItems = rawData
                .map((json) => DeliveryItem.fromJson(json))
                .toList();
          } catch (e) {
            print("Error parsing items: $e");
          }
        }
      } else {
        // Empty
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRequests() async {
    _isLoading = true;
    notifyListeners();
    // History fetching placeholder - delay removed
    _isLoading = false;
    notifyListeners();
  }



  void _loadMockRequests() {
    if (_requests.isNotEmpty) return;
    _requests.addAll([
      DeliveryRequest(
        id: 'DEL-001',
        restaurantName: 'The Italian Bistro',
        items: [
          CartItem(
            item: DeliveryItem(
              id: 'pasta-1',
              name: 'Spaghetti Carbonara',
              image:
                  'https://images.unsplash.com/photo-1600891964599-f61ba0e24092?auto=format&w=800',
              description:
                  'Classic pasta with eggs, cheese, pancetta, and pepper.',
              price: 18.0,
              category: 'Main Course',
              restaurantId: 'rest-1',
            ),
            quantity: 2,
          ),
        ],
        totalPrice: 36.0,
        deliveryDate: DateTime.now(),
        timeSlot: '07:00 PM',
        status: 'Delivered',
        customerNotes: 'Qorem ipsum dolor sit amet, consectetur ',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);
  }


  void selectRestaurant(String id) {
    if (_selectedRestaurantId != id) {
      _selectedRestaurantId = id;
      _cart.clear();
      notifyListeners();
    }
  }

  void addToCart(DeliveryItem item) {
    if (_cart.containsKey(item.id)) {
      _cart[item.id]!.quantity++;
    } else {
      _cart[item.id] = CartItem(item: item);
    }
    notifyListeners();
  }

  void removeFromCart(String itemId) {
    if (_cart.containsKey(itemId)) {
      if (_cart[itemId]!.quantity > 1) {
        _cart[itemId]!.quantity--;
      } else {
        _cart.remove(itemId);
      }
      notifyListeners();
    }
  }

  int getItemQuantity(String itemId) {
    return _cart[itemId]?.quantity ?? 0;
  }

  double get cartTotal {
    double total = 0;
    _cart.forEach((key, value) {
      total += value.total;
    });
    return total;
  }

  int get cartCount {
    int count = 0;
    _cart.forEach((key, value) {
      count += value.quantity;
    });
    return count;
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
    _cart.clear();
    _selectedRestaurantId = null;
    _selectedDate = null;
    _selectedTime = null;
    _isSearchVisible = false;
    _activeCategory = "All";
    _searchText = "";
    notifyListeners();
  }

  void toggleSearch() {
    _isSearchVisible = !_isSearchVisible;
    if (!_isSearchVisible) {
      _searchText = "";
    }
    notifyListeners();
  }

  void setCategory(String category) {
    _activeCategory = category;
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

  Future<void> addRequest(DeliveryRequest request) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));
    _requests.insert(0, request);

    _isLoading = false;
    resetFlow();
    notifyListeners();
  }
}
