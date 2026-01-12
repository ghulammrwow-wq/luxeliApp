import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';

class HotelLogo extends StatelessWidget {
  const HotelLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 55,
      height: 78,
      child: CustomSvgIcon(
        assetPath: AppSvgIcons.onboardingHome,
        fit: BoxFit.contain,
      ),
    );
  }
}
