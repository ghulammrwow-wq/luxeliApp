import 'package:flutter/foundation.dart';
import 'package:luxeli_app/features/housekeeping/models/filter_option.dart';

class FilterProvider with ChangeNotifier {
  FilterOptions _filters = FilterOptions();

  FilterOptions get filters => _filters;

  void setStatusFilter(String? status) {
    _filters = _filters.copyWith(status: status);
    notifyListeners();
  }

  void setDateFilter(DateTime? date) {
    _filters = _filters.copyWith(date: date);
    notifyListeners();
  }

  void clearFilters() {
    _filters = FilterOptions();
    notifyListeners();
  }
}
