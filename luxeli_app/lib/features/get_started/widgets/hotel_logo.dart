import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_icons.dart';

class HotelLogo extends StatelessWidget {
  const HotelLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 55,
        height: 78,
        child: Image.asset(AppIcons.iconLuxeli, fit: BoxFit.contain),
      ),
    );
  }
}
