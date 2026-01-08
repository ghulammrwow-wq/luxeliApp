import 'package:flutter/material.dart';
import 'custom_button.dart';

class CustomErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onOkPressed;

  const CustomErrorDialog({
    super.key,
    this.title = 'Request failed',
    this.message =
        'We couldn\'t process your request at this time. Please check your connection and try again.',
    this.onOkPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      alignment: const Alignment(0, 0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Decorative dots and error icon
            Stack(
              alignment: Alignment.center,
              children: [
                // Decorative dots around the icon
                Positioned(
                  top: 0,
                  left: 60,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.red[200],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 50,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.orange[200],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 5,
                  left: 40,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.orange[200],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 20,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.red[300],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 30,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.red[200],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: 5,
                  right: 70,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.red[300],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 15,
                  left: 70,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.orange[300],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),

                // Center error icon (X mark)
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 50,
                    weight: 700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1a1a1a),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            CustomButton(
              text: 'OK',
              onPressed: () {
                if (onOkPressed != null) {
                  onOkPressed!();
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  static void show(
    BuildContext context, {
    String? title,
    String? message,
    VoidCallback? onOkPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CustomErrorDialog(
        title: title ?? 'Request failed',
        message: message ?? 'Something went wrong. Please try again.',
        onOkPressed: onOkPressed,
      ),
    );
  }
}
