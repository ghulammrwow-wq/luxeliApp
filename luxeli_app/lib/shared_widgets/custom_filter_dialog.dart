import 'package:flutter/material.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/shared_widgets/providers/filter_ui_provider.dart';

class CustomFilterDialog extends StatelessWidget {
  const CustomFilterDialog({super.key});

  static Future<void> show(BuildContext context) {
    final housekeepingProvider = Provider.of<HousekeepingProvider>(
      context,
      listen: false,
    );
    final filterUI = Provider.of<FilterUIProvider>(context, listen: false);

    // Initialize temporary UI state from the actual provider state
    filterUI.initialize(
      housekeepingProvider.filterStatus,
      housekeepingProvider.filterDate,
    );

    return showDialog(
      context: context,
      builder: (context) => const CustomFilterDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterUI = Provider.of<FilterUIProvider>(context);

    return Dialog(
      alignment: Alignment.bottomCenter,
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildStatusField(context, filterUI),
            const SizedBox(height: 20),
            _buildDateField(context, filterUI),
            const SizedBox(height: 24),
            _buildApplyButton(context, filterUI),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Spacer(),
        const Text(
          'Filter',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.close, color: Colors.black54, size: 24),
        ),
      ],
    );
  }

  Widget _buildStatusField(BuildContext context, FilterUIProvider filterUI) {
    return GestureDetector(
      onTap: () => _showStatusPicker(context, filterUI),
      child: AbsorbPointer(
        child: TextFormField(
          decoration: _inputDecoration(
            label: 'Status',
            hint: 'Select',
            suffixIcon: Icons.keyboard_arrow_down,
          ),
          controller: TextEditingController(
            text: filterUI.selectedStatus ?? '',
          ),
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ),
    );
  }

  Widget _buildDateField(BuildContext context, FilterUIProvider filterUI) {
    return GestureDetector(
      onTap: () => _selectDate(context, filterUI),
      child: AbsorbPointer(
        child: TextFormField(
          decoration: _inputDecoration(
            label: 'Date',
            hint: '15/09/2025',
            suffixIcon: Icons.calendar_today,
          ),
          controller: TextEditingController(
            text: filterUI.selectedDate != null
                ? _formatDate(filterUI.selectedDate!)
                : '',
          ),
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context, FilterUIProvider filterUI) {
    return SizedBox(
      width: double.infinity,
      child: CustomButton(
        text: "Apply",
        onPressed: () {
          Provider.of<HousekeepingProvider>(
            context,
            listen: false,
          ).setFilters(filterUI.selectedStatus, filterUI.selectedDate);
          Navigator.pop(context);
        },
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Color(0xFF666666),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE9EAEC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE9EAEC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE9EAEC)),
      ),
      suffixIcon: Icon(
        suffixIcon,
        color: Colors.black54,
        size: suffixIcon == Icons.calendar_today ? 18 : 24,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    FilterUIProvider filterUI,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: filterUI.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      filterUI.setDate(picked);
    }
  }

  void _showStatusPicker(BuildContext context, FilterUIProvider filterUI) {
    final List<String> statusOptions = ['Pending', 'Completed'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: statusOptions.map((status) {
              return ListTile(
                title: Text(status, style: const TextStyle(fontSize: 16)),
                onTap: () {
                  filterUI.setStatus(status);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }
}
