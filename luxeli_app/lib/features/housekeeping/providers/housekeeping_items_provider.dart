import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';

class HousekeepingItemsProvider with ChangeNotifier {
  final Map<String, int> _selectedItems = {};
  String _activeCategory = "All";
  String _searchText = "";
  String? _highlightedItemId;

  // Delivery details
  String _deliveryMethod = "Drop at door";
  String _priority = "Urgent";
  TimeOfDay _startTime = const TimeOfDay(hour: 15, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 15, minute: 30);

  final List<String> _categories = [
    "All",
    "Bathroom",
    "Bedroom",
    "Kitchen",
    "Living Room",
  ];

  final List<HousekeepingItem> _availableItems = [
    // Bathroom
    HousekeepingItem(
      id: "b1",
      title: "Fresh Towels",
      category: "Bathroom",
      imageUrl:
          "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=800",
    ),
    HousekeepingItem(
      id: "b2",
      title: "Toiletries Kit",
      category: "Bathroom",
      imageUrl:
          "https://images.unsplash.com/photo-1600857062241-98e5dba7f214?q=80&w=800",
    ),
    HousekeepingItem(
      id: "b3",
      title: "Bath Mat",
      category: "Bathroom",
      imageUrl:
          "https://images.unsplash.com/photo-1620916566398-39f1143ab7be?q=80&w=800",
    ),
    // Bedroom
    HousekeepingItem(
      id: "br1",
      title: "Pillow Case",
      category: "Bedroom",
      imageUrl:
          "https://images.unsplash.com/photo-1629949009765-40f74d06f131?q=80&w=800",
    ),
    HousekeepingItem(
      id: "br2",
      title: "Extra Blanket",
      category: "Bedroom",
      imageUrl:
          "https://images.unsplash.com/photo-1580302521144-187e7423e91f?q=80&w=800",
    ),
    HousekeepingItem(
      id: "br3",
      title: "Bedsheet Set",
      category: "Bedroom",
      imageUrl:
          "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?q=80&w=800",
    ),
    // Kitchen
    HousekeepingItem(
      id: "k1",
      title: "Drinking Water",
      category: "Kitchen",
      imageUrl:
          "https://images.unsplash.com/photo-1548839140-29a749e1cf4d?q=80&w=800",
    ),
    HousekeepingItem(
      id: "k2",
      title: "Tea & Coffee",
      category: "Kitchen",
      imageUrl:
          "https://images.unsplash.com/photo-1544787210-2213d4b68420?q=80&w=800",
    ),
    HousekeepingItem(
      id: "k3",
      title: "Cutlery Set",
      category: "Kitchen",
      imageUrl:
          "https://images.unsplash.com/photo-1543362906-acfc16c67564?q=80&w=800",
    ),
    // Living Room
    HousekeepingItem(
      id: "l1",
      title: "TV Remote",
      category: "Living Room",
      imageUrl:
          "https://images.unsplash.com/photo-1593305841991-05c297ba4575?q=80&w=800",
    ),
    HousekeepingItem(
      id: "l2",
      title: "Tissues Box",
      category: "Living Room",
      imageUrl:
          "https://images.unsplash.com/photo-1584622781564-1d987f7333c1?q=80&w=800",
    ),
    HousekeepingItem(
      id: "l3",
      title: "Air Freshener",
      category: "Living Room",
      imageUrl:
          "https://images.unsplash.com/photo-1617503752587-97d2103a96ea?q=80&w=800",
    ),
  ];

  // Getters
  Map<String, int> get selectedItems => _selectedItems;
  List<String> get categories => _categories;
  String get activeCategory => _activeCategory;
  String? get highlightedItemId => _highlightedItemId;
  List<HousekeepingItem> get availableItems => _availableItems;
  String get deliveryMethod => _deliveryMethod;
  String get priority => _priority;
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;

  int get totalItemCount => _selectedItems.values.fold(0, (sum, q) => sum + q);

  List<HousekeepingItem> get filteredItems {
    return _availableItems.where((item) {
      final matchesCategory =
          _activeCategory == "All" || item.category == _activeCategory;
      final matchesSearch = item.title.toLowerCase().contains(
        _searchText.toLowerCase(),
      );
      return matchesCategory && matchesSearch;
    }).toList();
  }

  // Methods
  void updateItemQuantity(String itemId, int delta) {
    final current = _selectedItems[itemId] ?? 0;
    final newValue = current + delta;
    if (newValue <= 0) {
      _selectedItems.remove(itemId);
    } else {
      _selectedItems[itemId] = newValue;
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

  void setHighlightedItem(String? itemId) {
    _highlightedItemId = itemId;
    notifyListeners();
  }

  void setDeliveryMethod(String method) {
    _deliveryMethod = method;
    notifyListeners();
  }

  void setPriority(String priority) {
    _priority = priority;
    notifyListeners();
  }

  void setStartTime(TimeOfDay time) {
    _startTime = time;
    notifyListeners();
  }

  void setEndTime(TimeOfDay time) {
    _endTime = time;
    notifyListeners();
  }

  void clearSelection() {
    _selectedItems.clear();
    _activeCategory = "All";
    _searchText = "";
    _highlightedItemId = null;
    notifyListeners();
  }
}
