import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/add_request_dailog.dart';
import 'package:luxeli_app/features/housekeeping/widgets/custom_appbar.dart';
import 'package:luxeli_app/features/housekeeping/widgets/custom_button.dart';
import 'package:luxeli_app/features/housekeeping/widgets/filter_dailog.dart';
import 'package:provider/provider.dart';

class HousekeepingScreen extends StatelessWidget {
  const HousekeepingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final requestProvider = Provider.of<HousekeepingProvider>(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Housekeeping',
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const FilterDialog(),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Housekeeping Service Section
            const Text(
              'Housekeeping service',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Keep your room spotless and comfortable.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 24),

            // Requests Section
            const Text(
              'Requests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Requests List or Empty State
            Expanded(
              child: requestProvider.hasRequests
                  ? ListView.builder(
                      itemCount: requestProvider.requests.length,
                      itemBuilder: (context, index) {
                        final request = requestProvider.requests[index];
                        return Card(
                          child: ListTile(
                            title: Text(request.title),
                            subtitle: Text(request.description),
                            trailing: Text(
                              request.status,
                              style: TextStyle(
                                color: _getStatusColor(request.status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cleaning_services,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No requests available',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
            ),

            // Add New Request Button
            const SizedBox(height: 16),
            CustomButton(
              text: 'Add new request',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddRequestDialog(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
