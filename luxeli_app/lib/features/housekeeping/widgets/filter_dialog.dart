import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/requests/models/request_model.dart';
import '../providers/housekeeping_provider.dart';
import '../widgets/custom_button.dart';
import '../../../ui_components/textfields/custom_textfield.dart';

class FilterDialog extends StatefulWidget {
  const FilterDialog({Key? key}) : super(key: key);

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  late RequestStatus _selectedStatus;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<HousekeepingProvider>(context, listen: false);
    _selectedStatus = provider.filterStatus;
    _selectedDate = provider.filterDate;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HousekeepingProvider>(context, listen: false);

    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Filter',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFF1E2A4D),
                        fontFamily: 'Inter',
                      ),
                    ),
                    GestureDetector(
                      onTap: () => provider.hideFilterDialog(),
                      child: const Icon(
                        Icons.close,
                        color: Color(0xFF1E2A4D),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Status',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Color(0xFF1E2A4D),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<RequestStatus>(
                  value: _selectedStatus,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: RequestStatus.pending,
                      child: Text('Pending'),
                    ),
                    DropdownMenuItem(
                      value: RequestStatus.completed,
                      child: Text('Completed'),
                    ),
                    DropdownMenuItem(
                      value: RequestStatus.cancelled,
                      child: Text('Cancelled'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Date',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Color(0xFF1E2A4D),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickDate,
                  child: CustomTextField(
                    controller: TextEditingController(
                      text: _selectedDate != null
                          ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                          : '',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Apply',
                  onPressed: () {
                    provider.setFilterStatus(_selectedStatus);
                    provider.setFilterDate(_selectedDate);
                    provider.hideFilterDialog();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
