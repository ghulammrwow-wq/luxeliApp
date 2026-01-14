import 'package:flutter/material.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';

class DeliveryProvider with ChangeNotifier {
  final List<DeliveryRequest> _requests = [];
  bool _isLoading = false;

  final List<Map<String, String>> restaurants = [
    {"id": "rest-1", "name": "The Italian Bistro"},
    {"id": "rest-2", "name": "Burger Haven"},
    {"id": "rest-3", "name": "Sushi Zen"},
  ];

  final List<DeliveryItem> menuItems = [
    DeliveryItem(
      id: 'food-1',
      name: 'Classic Margherita',
      image: 'assets/images/onboarding/food1.jpg',
      description: 'Tomato sauce, fresh mozzarella, basil, and olive oil.',
      price: 15.0,
      category: 'Popular',
      restaurantId: 'rest-1',
    ),
    DeliveryItem(
      id: 'food-2',
      name: 'Spaghetti Carbonara',
      image: 'assets/images/onboarding/food2.jpg',
      description: 'Egg, pecorino romano, guanciale, and black pepper.',
      price: 18.0,
      category: 'Main Dish',
      restaurantId: 'rest-1',
    ),
    DeliveryItem(
      id: 'food-3',
      name: 'Truffle Burger',
      image: 'assets/images/onboarding/food3.jpg',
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

  List<DeliveryRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  Map<String, CartItem> get cart => _cart;
  String? get selectedRestaurantId => _selectedRestaurantId;
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  int get currentStep => _currentStep;

  DeliveryProvider() {
    _loadMockRequests();
  }

  void _loadMockRequests() {
    _requests.addAll([
      DeliveryRequest(
        id: 'DEL-001',
        restaurantName: 'The Italian Bistro',
        items: [
          CartItem(
            item: DeliveryItem(
              id: 'pasta-1',
              name: 'Spaghetti Carbonara',
              image: 'assets/images/onboarding/food1.jpg',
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
