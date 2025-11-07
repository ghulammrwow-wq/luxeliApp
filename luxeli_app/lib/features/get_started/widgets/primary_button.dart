import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double? width;

  const PrimaryButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 351,
      height: 48,
      decoration: BoxDecoration(
        color: Color(0xFF01286B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Fustat',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.56,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
