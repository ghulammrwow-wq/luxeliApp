import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/laundry/providers/laundry_ui_provider.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_service_selector.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_unit_counter.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_schedule_section.dart';

class RequestLaundryModal extends StatelessWidget {
  const RequestLaundryModal({super.key});

  static void show(BuildContext context) {
    context.read<LaundryUIProvider>().reset();
    showDialog(context: context, builder: (_) => const RequestLaundryModal());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const Divider(),
              const SizedBox(height: 8),
              _buildSubtitle(),
              const SizedBox(height: 16),
             
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: LaundryServiceSelector(),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: LaundryUnitCounter(),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: LaundryScheduleSection(),
              ),
              const SizedBox(height: 24),
              _buildSubmitButton(context),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 40),
          const Text(
            'Request laundry',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Fustat',
              color: Colors.black,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        'Choose your preferred service and let us handle the rest.',
        style: TextStyle(color: Colors.black54,
        fontFamily: 'Fustat',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A3B78),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Send request',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
