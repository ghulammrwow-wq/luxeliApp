import 'package:flutter/material.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double? size;
  final double? iconSize;
  final Color? borderColor;

  const CustomBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size,
    this.iconSize,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed ?? () => Navigator.pop(context),
      child: Container(
        width: size ?? 38,
        height: size ?? 38,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor ?? const Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.arrow_back,
          color: iconColor ?? const Color(0xFF8A9096),
          size: iconSize ?? 18,
        ),
      ),
    );
  }
}
