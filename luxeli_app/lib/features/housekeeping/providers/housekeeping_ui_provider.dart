import 'package:flutter/material.dart';

class HousekeepingUIProvider extends ChangeNotifier {
  // CleaningRequestModal State
  String _selectedCleaningType = 'Full room';
  String _startTime = '09:00 AM';
  String _endTime = '09:30 AM';
  DateTime _selectedDate = DateTime.now();

  String get selectedCleaningType => _selectedCleaningType;
  String get selectedTime => '$_startTime - $_endTime';
  String get startTime => _startTime;
  String get endTime => _endTime;
  DateTime get selectedDate => _selectedDate;

  void setSelectedCleaningType(String type) {
    _selectedCleaningType = type;
    notifyListeners();
  }

  void setStartTime(String time) {
    _startTime = time;
    notifyListeners();
  }

  void setEndTime(String time) {
    _endTime = time;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Confirm Sheet UI State
  bool _isItemsExpanded = true;
  bool _isDeliveryExpanded = true;

  bool get isItemsExpanded => _isItemsExpanded;
  bool get isDeliveryExpanded => _isDeliveryExpanded;

  void toggleItemsExpanded() {
    _isItemsExpanded = !_isItemsExpanded;
    notifyListeners();
  }

  void toggleDeliveryExpanded() {
    _isDeliveryExpanded = !_isDeliveryExpanded;
    notifyListeners();
  }

  // Reset UI states
  void resetModalState() {
    _selectedCleaningType = 'Full room';
    _startTime = '09:00 AM';
    _endTime = '09:30 AM';
    _isItemsExpanded = true;
    _isDeliveryExpanded = true;
    notifyListeners();
  }
}
