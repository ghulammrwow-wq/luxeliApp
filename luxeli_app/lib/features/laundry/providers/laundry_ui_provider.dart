import 'package:flutter/material.dart';

class LaundryUIProvider with ChangeNotifier {
  int _selectedService = 0;
  int _units = 1;
  String _pickupDay = 'Today';
  String _priority = 'Normal';

  int get selectedService => _selectedService;
  int get units => _units;
  String get pickupDay => _pickupDay;
  String get priority => _priority;

  void setSelectedService(int index) {
    _selectedService = index;
    notifyListeners();
  }

  void incrementUnits() {
    _units++;
    notifyListeners();
  }

  void decrementUnits() {
    if (_units > 1) {
      _units--;
      notifyListeners();
    }
  }

  void setPickupDay(String day) {
    _pickupDay = day;
    notifyListeners();
  }

  void setPriority(String priority) {
    _priority = priority;
    notifyListeners();
  }

  void reset() {
    _selectedService = 0;
    _units = 1;
    _pickupDay = 'Today';
    _priority = 'Normal';
    notifyListeners();
  }
}
