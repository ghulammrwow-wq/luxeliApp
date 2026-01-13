import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import '../providers/housekeeping_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class AddRequestScreen extends StatelessWidget {
  AddRequestScreen({super.key});

  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<String> _serviceType = ValueNotifier<String>('');
  final ValueNotifier<String> _notes = ValueNotifier<String>('');

  @override
  Widget build(BuildContext context) {
    void submitRequest() {
      if (_formKey.currentState!.validate()) {
        const uuid = Uuid();
        final String requestId = uuid.v4();

        final qrProvider = Provider.of<QRScannerProvider>(
          context,
          listen: false,
        );
        final roomId = qrProvider.scannedRoom?.roomId;
        final partnerId = qrProvider.scannedRoom?.partnerId;
        final roomName = qrProvider.scannedRoom?.roomName;
        final guestName = qrProvider.assignedGuest?.guestName;
        final guestPhone = qrProvider.assignedGuest?.guestPhone;

        final newRequest = HousekeepingRequest(
          id: requestId,
          serviceType: _serviceType.value,
          requestTime: DateTime.now(),
          status: 'Pending',
          notes: _notes.value.isEmpty ? null : _notes.value,
          roomId: roomId,
          partnerId: partnerId,
          roomName: roomName,
          guestName: guestName,
          guestPhone: guestPhone,
        );

        Provider.of<HousekeepingProvider>(context, listen: false)
            .addRequest(newRequest)
            .then((_) {
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            })
            .catchError((e) {
              if (context.mounted) {
                final provider = Provider.of<HousekeepingProvider>(
                  context,
                  listen: false,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      provider.error ??
                          e.toString().replaceFirst('Exception: ', ''),
                    ),
                  ),
                );
              }
            });
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Request'),
        backgroundColor: const Color(0xFF0A3B78),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                onChanged: (value) => _serviceType.value = value,
                decoration: InputDecoration(
                  labelText: 'Service Type',
                  hintText: 'e.g., Room Cleaning, Towel Change, Minibar Refill',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a service type';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                onChanged: (value) => _notes.value = value,
                decoration: InputDecoration(
                  labelText: 'Additional Notes (Optional)',
                  hintText: 'e.g., Please clean after 2 PM',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              CustomButton(
                onPressed: submitRequest,
                text: 'Submit Request',
                backgroundColor: const Color(0xFF0A3B78),
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 16,
                ),
                fontSize: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
