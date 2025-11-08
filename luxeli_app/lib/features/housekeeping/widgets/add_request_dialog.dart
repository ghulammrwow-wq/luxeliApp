import 'package:flutter/material.dart';
import 'package:luxeli_app/features/requests/models/request_model.dart';
import 'package:provider/provider.dart';
import '../providers/housekeeping_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_cards.dart';
import '../models/cleaning_request.dart';

class AddRequestDialog extends StatefulWidget {
  const AddRequestDialog({Key? key}) : super(key: key);

  @override
  State<AddRequestDialog> createState() => _AddRequestDialogState();
}

class _AddRequestDialogState extends State<AddRequestDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  RequestType? _selectedType;

  @override
  void initState() {
    super.initState();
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
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add new request',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xFF1E2A4D),
                        fontFamily: 'Inter',
                      ),
                    ),
                    GestureDetector(
                      onTap: () => provider.hideAddRequestDialog(),
                      child: const Icon(
                        Icons.close,
                        color: Color(0xFF1E2A4D),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tell us what kind of request you want to make.',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Color(0xFF7B7B7B),
                    fontFamily: 'Inter',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = RequestType.housekeeping;
                          });
                        },
                        child: CustomCard(
                          icon: Icons.cleaning_services_outlined,
                          title: 'Housekeeping',
                          isSelected: _selectedType == RequestType.housekeeping,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = RequestType.maintenance;
                          });
                        },
                        child: CustomCard(
                          icon: Icons.build_outlined,
                          title: 'Maintenance',
                          isSelected: _selectedType == RequestType.maintenance,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Submit',
                  onPressed: _selectedType == null
                      ? null
                      : () {
                          // For demo, add a dummy request
                          final newRequest = CleaningRequest(
                            id: DateTime.now().millisecondsSinceEpoch
                                .toString(),
                            type: _selectedType!,
                            title: _selectedType == RequestType.housekeeping
                                ? 'Housekeeping request'
                                : 'Maintenance request',
                            description:
                                _selectedType == RequestType.housekeeping
                                ? 'Housekeeping service needed'
                                : 'Maintenance service needed',
                            date: DateTime.now(),
                            status: 'pending',
                            itemsNeeded: [],
                          );
                          provider.addRequest(newRequest);
                          provider.hideAddRequestDialog();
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
