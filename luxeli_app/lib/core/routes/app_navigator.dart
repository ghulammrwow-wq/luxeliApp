import 'package:flutter/material.dart';

class AppNavigator {
  static void pushReplacementNamed(BuildContext context, String route) {
    Navigator.pushReplacementNamed(context, route);
  }

  static void pushNamed(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  static void pop(BuildContext context) {
    Navigator.pop(context);
  }
}
