import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';

class HousekeepingRequestCard extends StatelessWidget {
  final HousekeepingRequest request;

  const HousekeepingRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final isPending =
        request.status.toLowerCase() == 'pending' ||
        request.status.toLowerCase() == 'new';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ID : ${request.id.length > 5 ? request.id.substring(0, 5) : request.id}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Fustat',
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  DateFormat('dd/MM/yyyy hh:mm a').format(request.requestTime),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Fustat',
                    color: Color(0xFF9EA3A8),
                  ),
                ),
              ],
            ),
            _buildStatusTag(request.status),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Request type',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontFamily: 'Fustat',
                color: Color(0xFF666666),
              ),
            ),
            Text(
              request.serviceType,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Fustat',
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  // View Details Dialog
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Request #${request.id.substring(0, 5)}'),
                      content: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Status: ${request.status}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (request.items != null) ...[
                              const Text(
                                'Items:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              ...request.items!.entries.map(
                                (e) => Text('- ${e.key}: x${e.value}'),
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (request.notes != null &&
                                request.notes!.isNotEmpty) ...[
                              const Text(
                                'Details:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(request.notes!),
                            ],
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF333333),
                  side: const BorderSide(color: Color(0xFFE9EAEC)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'View details',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Fustat',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (isPending) ...[
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Cancel Request
                    context.read<HousekeepingProvider>().updateRequestStatus(
                      request,
                      'cancelled',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEBEE),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Cancel request',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Fustat',
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: Color(0xFFF1F1F1)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStatusTag(String status) {
    Color backgroundColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'pending':
      case 'new':
        backgroundColor = const Color(0xFFFFF3E0); // Light orange
        textColor = const Color(0xFFEF6C00);
        break;
      case 'completed':
        backgroundColor = const Color(0xFFE8F5E9); // Light green
        textColor = const Color(0xFF2E7D32);
        break;
      case 'cancelled':
        backgroundColor = const Color(0xFFFFEBEE); // Light red
        textColor = const Color(0xFFC62828);
        break;
      default:
        backgroundColor = const Color(0xFFF5F5F5);
        textColor = const Color(0xFF616161);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'Fustat',
          color: textColor,
        ),
      ),
    );
  }
}
