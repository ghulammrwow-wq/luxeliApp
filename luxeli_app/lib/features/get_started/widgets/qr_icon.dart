import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';

class QrIcon extends StatelessWidget {
  const QrIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomSvgIcon(
        assetPath: AppSvgIcons.qrCode,
        height: 64,
        width: 64,
        fit: BoxFit.contain,
      ),
    );
  }
}
