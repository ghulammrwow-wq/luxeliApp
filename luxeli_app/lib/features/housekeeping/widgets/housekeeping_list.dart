import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_request_card.dart';

class HousekeepingList extends StatelessWidget {
  final List<HousekeepingRequest>? requests;
  const HousekeepingList({super.key, this.requests});

  @override
  Widget build(BuildContext context) {
    return Consumer<HousekeepingProvider>(
      builder: (context, provider, child) {
        final List<HousekeepingRequest> displayRequests =
            requests ?? provider.requests;
        if (displayRequests.isEmpty) {
          return _buildNoRequestsState();
        }
        final Map<String, List<HousekeepingRequest>> groupedRequests = {};
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = DateTime(now.year, now.month, now.day - 1);

        for (var request in displayRequests) {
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

        final sortedKeys = groupedRequests.keys.toList();
        sortedKeys.sort((a, b) {
          if (a == 'Today') return -1;
          if (b == 'Today') return 1;
          if (a == 'Yesterday') return -1;
          if (b == 'Yesterday') return 1;
          try {
            final dateA = DateFormat('dd/MM/yyyy').parse(a);
            final dateB = DateFormat('dd/MM/yyyy').parse(b);
            return dateB.compareTo(dateA);
          } catch (e) {
            return 0;
          }
        });

        return ListView.builder(
          itemCount: sortedKeys.length,
          itemBuilder: (context, index) {
            final dateKey = sortedKeys[index];
            final requestsForDate = groupedRequests[dateKey]!;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),

                  Divider(),

                  ...requestsForDate.map(
                    (request) => HousekeepingRequestCard(request: request),
                  ),
                ],
              ),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFBBDEFB), width: 2),
            ),
            child: CustomSvgIcon(assetPath: AppSvgIcons.whiteCleaningBucket),
          ),
          const SizedBox(height: 16),
          const Text(
            'No requests ',
            style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E)),
          ),
        ],
      ),
    );
  }
}
