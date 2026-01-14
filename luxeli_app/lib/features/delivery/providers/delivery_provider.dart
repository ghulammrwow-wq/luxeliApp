import 'package:flutter/material.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';

class DeliveryProvider with ChangeNotifier {
  final List<DeliveryRequest> _requests = [];
  bool _isLoading = false;
  bool _isInitialized = false;

  final List<Map<String, String>> restaurants = [
    {"id": "rest-1", "name": "The Italian Bistro"},
    {"id": "rest-2", "name": "Burger Haven"},
    {"id": "rest-3", "name": "Sushi Zen"},
  ];

  final List<String> categories = [
    "All",
    "Popular",
    "Starter",
    "Main Dish",
    "Desserts",
    "Drinks",
  ];

  final List<DeliveryItem> menuItems = [
    DeliveryItem(
      id: 'food-1',
      name: 'Classic Margherita',
      image:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&w=800',
      description: 'Tomato sauce, fresh mozzarella, basil, and olive oil.',
      price: 15.0,
      category: 'Popular',
      restaurantId: 'rest-1',
    ),
    DeliveryItem(
      id: 'food-2',
      name: 'Spaghetti Carbonara',
      image:
          'https://images.unsplash.com/photo-1600891964599-f61ba0e24092?auto=format&w=800',
      description: 'Egg, pecorino romano, guanciale, and black pepper.',
      price: 18.0,
      category: 'Main Dish',
      restaurantId: 'rest-1',
    ),
    DeliveryItem(
      id: 'food-3',
      name: 'Truffle Burger',
      image:
          'https://images.unsplash.com/photo-1552332386-f8dd00dc2f85?auto=format&w=800',
      description: 'Brioche bun, wagyu beef, truffle aioli, and swiss cheese.',
      price: 22.0,
      category: 'Popular',
      restaurantId: 'rest-2',
    ),
  ];

  // Cart & Flow state
  final Map<String, CartItem> _cart = {};
  String? _selectedRestaurantId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _currentStep = 1;

  // UI State
  bool _isSearchVisible = false;
  String _selectedCategory = "All";
  String _searchText = "";
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;

  List<DeliveryRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  Map<String, CartItem> get cart => _cart;
  String? get selectedRestaurantId => _selectedRestaurantId;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  int get currentStep => _currentStep;
  bool get isSearchVisible => _isSearchVisible;
  String get selectedCategory => _selectedCategory;
  String get searchText => _searchText;
  bool get isRequestInfoExpanded => _isRequestInfoExpanded;
  bool get isServiceDetailsExpanded => _isServiceDetailsExpanded;

  DeliveryProvider();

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
        customerNotes: 'No onions please.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);
  }

  void selectRestaurant(String id) {
    if (_selectedRestaurantId != id) {
      _selectedRestaurantId = id;
      _cart.clear(); // Clear cart when switching restaurants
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
    _selectedCategory = "All";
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
    _selectedCategory = category;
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

    // Mock API delay
    await Future.delayed(const Duration(seconds: 1));
    _requests.insert(0, request);

    _isLoading = false;
    resetFlow();
    notifyListeners();
  }
}
