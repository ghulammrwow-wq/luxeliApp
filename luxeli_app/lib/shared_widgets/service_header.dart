import 'package:flutter/material.dart';
import 'package:luxeli_app/shared_widgets/arrow_back_button.dart';

class ServiceHeader extends StatelessWidget {
  final String backTitle;
  final String title;
  final String description;
  final String imagePath;
  final VoidCallback? onBack;

  const ServiceHeader({
    super.key,
    required this.backTitle,
    required this.title,
    required this.description,
    required this.imagePath,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF6F7F8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CustomBackButton(
                      onPressed: onBack,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      backTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Fustat",
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: "Fustat",
                    color: Color(0xFF666666),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: "Fustat",
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          /// 🔹 Right Side Image
          Image.asset(imagePath, height: 120, fit: BoxFit.contain),
        ],
      ),
    );
  }
}
