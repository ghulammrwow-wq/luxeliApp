import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/housekeeping_provider.dart';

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

        final newRequest = HousekeepingRequest(
          id: requestId,
          serviceType: _serviceType.value,
          requestTime: DateTime.now(),
          status: 'Pending',
          notes: _notes.value.isEmpty ? null : _notes.value,
        );

        Provider.of<HousekeepingProvider>(
          context,
          listen: false,
        ).addRequest(newRequest);
        Navigator.of(context).pop();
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
              Center(
                child: ElevatedButton(
                  onPressed: submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A3B78),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                  ),
                  child: const Text(
                    'Submit Request',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
