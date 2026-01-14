import 'package:flutter/material.dart';

class HousekeepingUIProvider extends ChangeNotifier {
  // CleaningRequestModal State
  String _selectedCleaningType = 'Full room';
  String _selectedTime = '09:00 AM';

  String get selectedCleaningType => _selectedCleaningType;
  String get selectedTime => _selectedTime;

  void setSelectedCleaningType(String type) {
    _selectedCleaningType = type;
    notifyListeners();
  }

  void setSelectedTime(String time) {
    _selectedTime = time;
    notifyListeners();
  }

  // Reset UI states
  void resetModalState() {
    _selectedCleaningType = 'Full room';
    _selectedTime = '09:00 AM';
    notifyListeners();
  }
}
