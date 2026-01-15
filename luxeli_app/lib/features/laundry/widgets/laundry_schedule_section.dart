import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/laundry/providers/laundry_ui_provider.dart';

class LaundryScheduleSection extends StatelessWidget {
  const LaundryScheduleSection({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<LaundryUIProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pick up',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        _buildDropdown(
          context: context,
          value: uiProvider.pickupDay,
          items: ['Today', 'Tomorrow', 'Pick a date'],
          onChanged: (val) => uiProvider.setPickupDay(val!),
        ),
        const SizedBox(height: 8),
        _buildDropdown(
          context: context,
          value: uiProvider.priority,
          items: ['Normal', 'Urgent'],
          onChanged: (val) => uiProvider.setPriority(val!),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required BuildContext context,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(e),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
