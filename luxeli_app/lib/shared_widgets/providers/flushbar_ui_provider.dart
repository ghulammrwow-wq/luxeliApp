import 'package:flutter/material.dart';

class FlushbarUIProvider with ChangeNotifier {
  bool _blinkReverse = false;
  bool get blinkReverse => _blinkReverse;

  void toggleBlink() {
    _blinkReverse = !_blinkReverse;
    notifyListeners();
  }
}
