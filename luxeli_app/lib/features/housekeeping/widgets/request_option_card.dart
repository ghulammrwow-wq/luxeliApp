import 'package:flutter/material.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';

class RequestOptionCard extends StatelessWidget {
  final String assetPath;
  final String title;
  final VoidCallback onTap;

  const RequestOptionCard({
    super.key,
    required this.assetPath,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100, // Fixed height for consistency
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE0E0E0),
            width: 1,
          ), // Subtle border
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomSvgIcon(assetPath: assetPath, height: 28, width: 28),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: "Fustat",
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
