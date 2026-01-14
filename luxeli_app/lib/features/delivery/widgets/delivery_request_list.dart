import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_request_card.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_detail_view.dart';

class DeliveryRequestList extends StatelessWidget {
  final List<DeliveryRequest> requests;
  const DeliveryRequestList({super.key, required this.requests});

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const SizedBox.shrink();
    }

    final Map<String, List<DeliveryRequest>> groupedRequests = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    for (var request in requests) {
      final requestDate = DateTime(
        request.deliveryDate.year,
        request.deliveryDate.month,
        request.deliveryDate.day,
      );
      String dateKey;
      if (requestDate.isAtSameMomentAs(today)) {
        dateKey = 'Today';
      } else if (requestDate.isAtSameMomentAs(yesterday)) {
        dateKey = 'Yesterday';
      } else {
        dateKey = DateFormat('dd/MM/yyyy').format(request.deliveryDate);
      }
      groupedRequests.putIfAbsent(dateKey, () => []).add(request);
    }

    final sortedKeys = groupedRequests.keys.toList();
    // Simplified sorting for now
    sortedKeys.sort((a, b) {
      if (a == 'Today') return -1;
      if (b == 'Today') return 1;
      if (a == 'Yesterday') return -1;
      if (b == 'Yesterday') return 1;
      return b.compareTo(a);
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
              (request) => DeliveryRequestCard(
                request: request,
                onViewDetails: () {
                  DeliveryDetailView.show(context, request);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
