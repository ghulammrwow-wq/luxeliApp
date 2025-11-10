import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_icons.dart';

class HotelLogo extends StatelessWidget {
  const HotelLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(AppIcons.iconLuxeli, width: 55, height: 78),
    );
  }
}
