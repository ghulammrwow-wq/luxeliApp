import 'package:flutter/material.dart';

class ScannerUIProvider with ChangeNotifier {
  bool _reverse = false;
  bool get reverse => _reverse;

  void toggle() {
    _reverse = !_reverse;
    notifyListeners();
  }

  void reset() {
    _reverse = false;
    notifyListeners();
  }
}
