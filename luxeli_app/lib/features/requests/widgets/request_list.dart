import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';
import 'request_card.dart';

class RequestList extends StatelessWidget {
  const RequestList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RequestProvider>();
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (provider.todayRequests.isNotEmpty) ...[
              const Text(
                'Today',
                style: TextStyle(
                  fontFamily: 'Fustat',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 6),
              Divider(
                color: Colors.black12,
                thickness: 1,
              ),
              const SizedBox(height: 12),
              ...provider.todayRequests.map((request) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RequestCard(
                    key: ValueKey(request.id),
                    request: request,
                  ),
                );
              }),
              const SizedBox(height: 6),
            ],
            if (provider.yesterdayRequests.isNotEmpty) ...[
              const Text(
                'Yesterday',
                style: TextStyle(
                  fontFamily: 'Fustat',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 6),
              Divider(
                color: Colors.black12,
                thickness: 1,
              ),
              const SizedBox(height: 12),
              ...provider.yesterdayRequests.map((request) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RequestCard(
                    key: ValueKey(request.id),
                    request: request,
                  ),
                );
              }),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
