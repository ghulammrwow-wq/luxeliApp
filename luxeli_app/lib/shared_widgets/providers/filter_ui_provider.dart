import 'package:flutter/material.dart';

class FilterUIProvider with ChangeNotifier {
  String? _selectedStatus;
  DateTime? _selectedDate;

  String? get selectedStatus => _selectedStatus;
  DateTime? get selectedDate => _selectedDate;

  void initialize(String? status, DateTime? date) {
    _selectedStatus = status;
    _selectedDate = date;
    // No notifyListeners here usually if called in build or if we want to avoid extra rebuilds
    // but here we might want to ensure it's fresh.
  }

  void setStatus(String? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void reset() {
    _selectedStatus = null;
    _selectedDate = null;
    notifyListeners();
  }
}
