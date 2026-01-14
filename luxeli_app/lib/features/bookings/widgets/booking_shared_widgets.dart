import 'package:flutter/material.dart';

class BookingBottomSheetHeader extends StatelessWidget {
  final String title;
  final bool showProgress;
  final VoidCallback? onClose;

  const BookingBottomSheetHeader({
    super.key,
    required this.title,
    this.showProgress = false,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              child: GestureDetector(
                onTap: onClose ?? () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F7F8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: Color(0xFF8A9096),
                  ),
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFF1F1F1)),
      ],
    );
  }
}

class BookingStepIndicator extends StatelessWidget {
  final String title;
  final String subtitle;
  final int step;

  const BookingStepIndicator({
    super.key,
    required this.title,
    required this.subtitle,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: "Fustat",
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: "Fustat",
                  color: Color(0xFF9EA3A8),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: CircularProgressIndicator(
                value: step / 2,
                strokeWidth: 4,
                color: const Color(0xFF55C8F5),
                backgroundColor: const Color(0xFFEDF1F3),
              ),
            ),
            Text(
              "$step/2",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFamily: "Fustat",
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
