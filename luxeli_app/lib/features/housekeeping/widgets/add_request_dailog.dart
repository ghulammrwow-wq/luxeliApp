import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/cleaning_request.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/custom_button.dart';
import 'package:provider/provider.dart';

class AddRequestDialog extends StatefulWidget {
  const AddRequestDialog({Key? key}) : super(key: key);

  @override
  State<AddRequestDialog> createState() => _AddRequestDialogState();
}

class _AddRequestDialogState extends State<AddRequestDialog> {
  String? _selectedType;
  final List<String> _selectedItems = [];

  final List<String> _cleaningTypes = ['Custom cleaning', 'Items needed'];

  final List<String> _availableItems = [
    'Towels',
    'Toiletries',
    'Bed Linens',
    'Pillows',
    'Blankets',
    'Cleaning Supplies',
  ];

  @override
  Widget build(BuildContext context) {
    final requestProvider = Provider.of<HousekeepingProvider>(
      context,
      listen: false,
    );

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add new request',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tell us what kind of request you want to make.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Cleaning Type Selection
            Column(
              children: _cleaningTypes.map((type) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedType = type;
                        if (type != 'Items needed') {
                          _selectedItems.clear();
                        }
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _selectedType == type
                              ? Colors.black
                              : Colors.grey.shade300,
                          width: _selectedType == type ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        type,
                        style: TextStyle(
                          fontWeight: _selectedType == type
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            // Items Selection (only show if "Items needed" is selected)
            if (_selectedType == 'Items needed') ...[
              const SizedBox(height: 16),
              const Text(
                'Select items needed:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Column(
                children: _availableItems.map((item) {
                  return CheckboxListTile(
                    title: Text(item),
                    value: _selectedItems.contains(item),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedItems.add(item);
                        } else {
                          _selectedItems.remove(item);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 24),

            // Add Request Button
            CustomButton(
              text: 'Add Request',
              onPressed: _selectedType != null
                  ? () {
                      final newRequest = CleaningRequest(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: _selectedType!,
                        description: _selectedType == 'Items needed'
                            ? 'Items needed: ${_selectedItems.join(', ')}'
                            : 'Custom cleaning request',
                        date: DateTime.now(),
                        status: 'Pending',
                        itemsNeeded: _selectedItems,
                      );

                      requestProvider.addRequest(newRequest);
                      Navigator.of(context).pop();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
