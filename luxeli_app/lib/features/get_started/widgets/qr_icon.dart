import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_icons.dart';

class QrIcon extends StatelessWidget {
  const QrIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        AppIcons.qrCode,
        height: 64,
        width: 64,
        fit: BoxFit.contain,
      ),
    );
  }
}
