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

  List<HousekeepingItem> _availableItems = [];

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

  void setAvailableItems(List<HousekeepingItem> items) {
    _availableItems = items;

    // Dynamically update categories
    final Set<String> uniqueCategories = {'All'};
    for (var item in items) {
      uniqueCategories.add(item.category);
    }
    _categories.clear();
    _categories.addAll(
      uniqueCategories.toList()..sort((a, b) {
        if (a == 'All') return -1;
        if (b == 'All') return 1;
        return a.compareTo(b);
      }),
    );

    notifyListeners();
  }
}
