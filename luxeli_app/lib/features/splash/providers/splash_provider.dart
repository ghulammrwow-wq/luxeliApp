import 'dart:async';
import 'package:flutter/material.dart';
import 'package:luxeli_app/core/routes/app_navigator.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';

class SplashProvider extends ChangeNotifier {
  bool _timerStarted = false;
  Timer? _timer;

  void startTimer(BuildContext context) {
    if (!_timerStarted) {
      _timerStarted = true;
      _timer = Timer(const Duration(seconds: 3), () {
        AppNavigator.pushReplacementNamed(context, AppRoutes.languageSelector);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
