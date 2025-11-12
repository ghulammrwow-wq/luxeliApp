import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_request_card.dart';

class HousekeepingList extends StatelessWidget {
  const HousekeepingList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HousekeepingProvider>(
      builder: (context, provider, child) {
        final List<HousekeepingRequest> requests = provider.requests;
        if (requests.isEmpty) {
          return _buildNoRequestsState();
        }

        // Group requests by date
        final Map<String, List<HousekeepingRequest>> groupedRequests = {};
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = DateTime(now.year, now.month, now.day - 1);

        for (var request in requests) {
          final requestDate = DateTime(
            request.requestTime.year,
            request.requestTime.month,
            request.requestTime.day,
          );
          String dateKey;
          if (requestDate.isAtSameMomentAs(today)) {
            dateKey = 'Today';
          } else if (requestDate.isAtSameMomentAs(yesterday)) {
            dateKey = 'Yesterday';
          } else {
            dateKey = DateFormat('dd/MM/yyyy').format(request.requestTime);
          }
          groupedRequests.putIfAbsent(dateKey, () => []).add(request);
        }

        // Sort keys to display "Today", "Yesterday" first, then chronological
        final sortedKeys = groupedRequests.keys.toList();
        sortedKeys.sort((a, b) {
          if (a == 'Today') return -1;
          if (b == 'Today') return 1;
          if (a == 'Yesterday') return -1;
          if (b == 'Yesterday') return 1;
          // For other dates, sort descending (most recent first)
          try {
            final dateA = DateFormat('dd/MM/yyyy').parse(a);
            final dateB = DateFormat('dd/MM/yyyy').parse(b);
            return dateB.compareTo(dateA);
          } catch (e) {
            return 0; // Should not happen if dateKey is always formatted
          }
        });

        return ListView.builder(
          itemCount: sortedKeys.length,
          itemBuilder: (context, index) {
            final dateKey = sortedKeys[index];
            final requestsForDate = groupedRequests[dateKey]!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Text(
                    dateKey,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
                ...requestsForDate.map(
                  (request) => HousekeepingRequestCard(request: request),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD), // Light blue background
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFBBDEFB), width: 2),
            ),
            child: const Icon(
              Icons
                  .shopping_bag_outlined, // Or a more specific housekeeping icon
              size: 40,
              color: Color(0xFF2196F3), // Blue icon
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No requests available',
            style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E)),
          ),
        ],
      ),
    );
  }
}
