import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import '../../get_started/providers/language_provider.dart';

class LanguageSelectionDialog extends StatelessWidget {
  const LanguageSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, provider, child) {
        return Dialog(
          backgroundColor: Colors.white,
          alignment: const Alignment(0, 1), // Push lower
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: double.infinity, // Ensure max width
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Choose Your Language',
                  style: TextStyle(
                    fontFamily: "Fustat",
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1a1a1a),
                  ),
                ),
                const SizedBox(height: 24),

                ...provider.languages.map((language) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _LanguageOption(
                      flag: language.flagEmoji,
                      name: language.name,
                      code: language.code,
                      isSelected: language.isSelected,
                      onTap: () {
                        provider.selectLanguage(language.code);
                      },
                    ),
                  );
                }),

                const SizedBox(height: 12),

                // Confirm Button
                CustomButton(
                  text: 'Confirm',
                  onPressed: () {
                    Navigator.pop(context, provider.selectedLanguageCode);
                  },
                  backgroundColor: const Color(0xFF1e3a8a),
                  borderRadius: 12,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LanguageSelectionDialog(),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String name;
  final String code;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.name,
    required this.code,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFCBEDFF).withOpacity(0.4)
              : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFCBEDFF) : Colors.grey,
            width: 0.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular Flag
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: Center(
                child: Text(flag, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 4),
            // Language Name
            Text(
              name,
              style: TextStyle(
                fontFamily: "Fustat",
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF1e3a8a)
                    : const Color(0xFF1a1a1a),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
