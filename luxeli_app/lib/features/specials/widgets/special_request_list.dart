import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/specials/models/special_request_model.dart';
import 'package:luxeli_app/features/specials/widgets/special_request_card.dart';

class SpecialRequestList extends StatelessWidget {
  final List<SpecialRequestModel> requests;
  const SpecialRequestList({super.key, required this.requests});

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const SizedBox.shrink();
    }

    final Map<String, List<SpecialRequestModel>> groupedRequests = {};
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final dateKey = sortedKeys[index];
        final requestsForDate = groupedRequests[dateKey]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                dateKey,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Fustat",
                  color: Color(0xFF333333),
                ),
              ),
            ),
            ...requestsForDate.map(
              (request) => SpecialRequestCard(
                request: request,
                onViewDetails: () {
                  // TODO: Implement details view
                },
                onCancel: () {
                  // TODO: Implement cancel logic
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
