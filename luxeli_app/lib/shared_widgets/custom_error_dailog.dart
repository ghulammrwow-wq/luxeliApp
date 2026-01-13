import 'package:flutter/material.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'custom_button.dart';

class CustomErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onOkPressed;

  const CustomErrorDialog({
    super.key,
    this.title = 'Request failed',
    this.message =
        'Something went wrong while processing your request. Please try again later.',
    this.onOkPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      alignment: const Alignment(0, 1),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomSvgIcon(
                assetPath: AppSvgIcons.statusError,
                // ignore: deprecated_member_use
                color: Colors.redAccent,
                width: 80,
                height: 80,
              ),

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
        message:
            message ??
            'Something went wrong while processing your request. Please try again later.',
        onOkPressed: onOkPressed,
      ),
    );
  }
}
