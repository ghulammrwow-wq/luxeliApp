import 'package:flutter/material.dart';
import 'package:luxeli_app/features/language_selection/model/language_model.dart';

class LanguageOptionItem extends StatelessWidget {
  final LanguageModel language;
  final VoidCallback onTap;

  const LanguageOptionItem({
    Key? key,
    required this.language,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: language.isSelected ? Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: language.isSelected
                ? Color(0xFF90CAF9).withOpacity(0.5)
                : Color(0xFFE0E0E0),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(language.flagEmoji, style: TextStyle(fontSize: 24)),
            SizedBox(width: 12),
            Text(
              language.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: language.isSelected
                    ? FontWeight.w600
                    : FontWeight.w500,
                color: Colors.black87,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
