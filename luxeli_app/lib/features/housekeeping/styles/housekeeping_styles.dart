import 'package:flutter/material.dart';

class HousekeepingTextStyles {
  // Title styles
  static const TextStyle pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Color(0xFF333333),
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Color(0xFF333333),
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Color(0xFF333333),
  );

  static const TextStyle cleaningTypeTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Color(0xFF333333),
  );

  // Body styles
  static const TextStyle serviceDescription = TextStyle(
    fontSize: 16,
    color: Color(0xFF666666),
  );

  static const TextStyle dateText = TextStyle(
    fontSize: 14,
    color: Color(0xFF666666),
  );

  static const TextStyle labelText = TextStyle(
    fontSize: 14,
    color: Color(0xFF666666),
  );

  static const TextStyle valueText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Color(0xFF333333),
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle confirmButtonText = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const TextStyle optionCardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Color(0xFF333333),
  );

  static const TextStyle cleaningTypeCardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Color(0xFF333333),
  );

  static const TextStyle selectedCleaningTypeCardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: Color(0xFF2196F3),
  );

  static const TextStyle timeText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Color(0xFF333333),
  );

  static const TextStyle selectedTimeText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Color(0xFF2196F3),
  );

  // Status tag styles
  static const TextStyle pendingStatusText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.orange,
  );

  static const TextStyle completedStatusText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.green,
  );

  static const TextStyle cancelledStatusText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.red,
  );

  static const TextStyle defaultStatusText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.grey,
  );
}

class HousekeepingButtonStyles {
  static ButtonStyle elevatedButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF0A3B78),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 16),
  );

  static ButtonStyle confirmButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF0A3B78),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
  );

  static ButtonStyle outlinedButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: const Color(0xFF333333),
    side: const BorderSide(color: Color(0xFFE0E0E0)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(vertical: 12),
  );

  static ButtonStyle cancelButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.red,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(vertical: 12),
  );
}

class HousekeepingContainerStyles {
  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.withAlpha(25),
        spreadRadius: 1,
        blurRadius: 5,
        offset: const Offset(0, 3),
      ),
    ],
  );

  static BoxDecoration optionCardDecoration = BoxDecoration(
    color: const Color(0xFFF5F5F5),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
  );

  static BoxDecoration selectedCleaningTypeCardDecoration = BoxDecoration(
    color: const Color(0xFFE3F2FD),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFF2196F3), width: 2),
  );

  static BoxDecoration unselectedCleaningTypeCardDecoration = BoxDecoration(
    color: const Color(0xFFF5F5F5),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
  );

  static BoxDecoration timeContainerDecoration = BoxDecoration(
    color: const Color(0xFFF5F5F5),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: const Color(0xFFE0E0E0)),
  );

  static BoxDecoration selectedTimeContainerDecoration = BoxDecoration(
    color: const Color(0xFFE3F2FD),
    borderRadius: BorderRadius.circular(8),
  );

  static BoxDecoration unselectedTimeContainerDecoration = BoxDecoration(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(8),
  );
}
