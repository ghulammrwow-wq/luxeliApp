import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  // Accept either 'text' or 'label' for the button title.
  final String? text;
  final String? label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color backgroundColor;
  final Color textColor;
  final double borderRadius;
  final EdgeInsets padding;
  final double fontSize;

  const CustomButton({
    super.key,
    this.text,
    this.label,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor = const Color(0xFF0A3B78),
    this.textColor = Colors.white,
    this.borderRadius = 12.0,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
    this.fontSize = 16,
  }) : assert(
         text != null || label != null,
         'Either text or label must be provided for CustomButton',
       );

  @override
  Widget build(BuildContext context) {
    final String buttonLabel = label ?? text!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: (isLoading || onPressed == null) ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            padding: padding,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            disabledBackgroundColor: backgroundColor,
          ),
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  buttonLabel,
                  style: TextStyle(
                    fontFamily: "Fustat",
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }
}
