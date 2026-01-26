import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_config.dart';
import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';
import 'package:luxeli_app/features/delivery/services/delivery_service.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';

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

  DeliveryProvider(AppConfig config) : this._(ApiClient(config));

  DeliveryProvider._(this._apiClient) : _service = DeliveryService(_apiClient);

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

  Future<void> fetchDeliveryRequests({
    String? partnerId,
    bool forceRefresh = false,
  }) async {
    final pId = partnerId ?? _partnerId;
    if (pId == null) {
      return;
    }

    if (_isInitialized && !forceRefresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rawData = await _service.fetchDeliveryRequests(pId);

      _restaurants = [];
      _availableItems = [];

      for (var json in rawData) {
        if (json is Map) {
          final restId = (json['_id'] ?? json['id'] ?? '').toString();
          final restName = (json['restaurantName'] ?? json['name'] ?? 'Unknown')
              .toString();

          _restaurants.add({
            "id": restId,
            "name": restName,
            "image": (json['restaurantImage'] ?? json['image'] ?? '')
                .toString(),
          });

          // Extract items from this restaurant if they exist (e.g., in 'items' or 'menu' field)
          final items = json['items'] ?? json['menu'] ?? json['products'];
          if (items is List) {
            for (var itemJson in items) {
              if (itemJson is Map) {
                // Infuse restaurantId if missing
                final Map<String, dynamic> mappedItem = Map.from(itemJson);
                mappedItem['restaurantId'] ??= restId;
                _availableItems.add(DeliveryItem.fromJson(mappedItem));
              }
            }
          }
        }
      }

      if (_restaurants.isNotEmpty && _selectedRestaurantId == null) {
        _selectedRestaurantId = _restaurants.first['id'];
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching delivery data: $e');
    } finally {
      _isInitialized = true;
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

    try {
      final payload = {
        'restaurantName': request.restaurantName,
        'totalPrice': request.totalPrice,
        'deliveryDate': request.deliveryDate.toIso8601String(),
        'timeSlot': request.timeSlot,
        'status': request.status,
        'customerNotes': request.customerNotes,
        'items': request.items
            .map(
              (ci) => {
                'id': ci.item.id,
                'name': ci.item.name,
                'quantity': ci.quantity,
                'price': ci.item.price,
              },
            )
            .toList(),
      };

      final resp = await _apiClient.post(
        ApiEndpoints.inRoomDeliveryRequests,
        body: payload,
      );

      if (!resp.success) {
        throw Exception(resp.error ?? 'Failed to submit delivery order');
      }

      await fetchDeliveryRequests();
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
