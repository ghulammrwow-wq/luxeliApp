import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_images.dart';

class OnboardingLogo extends StatelessWidget {
  const OnboardingLogo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 43,
      width: 129,
      child: Image.asset(AppImages.logoScreenshot, fit: BoxFit.contain),
    );
  }
}
