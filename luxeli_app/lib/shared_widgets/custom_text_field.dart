import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;

  const CustomTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.maxLines = 1,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(
        fontSize: 14,
        fontFamily: "Fustat",
        color: Color(0xFF333333),
      ),
      decoration: InputDecoration(
        
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 11,
          fontFamily: "Font family/font-family-body",
          fontWeight: FontWeight.w500,
          color: Colors.black54,
        ),
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 14,
          fontFamily: "Poppins",
          fontWeight: FontWeight.w400,
          color: Colors.black54,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFFFFFFF),
       
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        // borderSide: BorderSide(color: Colors.black54),
          
        ),
        enabledBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),
         borderSide: BorderSide(color: Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0A3B78), width: 1),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }
}
