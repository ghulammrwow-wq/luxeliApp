import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import 'activity_card.dart';

class ActivityCardsSection extends StatelessWidget {
  const ActivityCardsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Today's Activity
                SizedBox(
                  width: 120,
                  child: ActivityCard(
                    label: "Today's Activity",
                    isEmpty: (provider.todayActivity.title?.isEmpty ?? true),
                    emptyIcon: Icons.calendar_today_outlined,
                    emptyMessage: 'No activity\nplanned today',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.todayActivity.title ?? '',
                          style: const TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          provider.todayActivity.subtitle ?? '',
                          style: const TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Next Cleaning
                SizedBox(
                  width: 120,
                  child: ActivityCard(
                    label: 'Next cleaning',
                    sublabel:
                        ((provider.nextCleaning.time?.isNotEmpty ?? false))
                        ? 'Starts in'
                        : null,
                    isEmpty: (provider.nextCleaning.time?.isEmpty ?? true),
                    emptyIcon: Icons.cleaning_services_outlined,
                    emptyMessage: 'No cleaning\nscheduled yet',
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            provider.nextCleaning.time ?? '',
                            style: const TextStyle(
                              fontFamily: 'Fustat',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Hours',
                          style: TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Your Food
                SizedBox(
                  width: 120,
                  child: ActivityCard(
                    label: 'Your Food',
                    isEmpty: (provider.foodOrder.status?.isEmpty ?? true),
                    emptyIcon: Icons.restaurant_outlined,
                    emptyMessage: 'No current\nfood orders',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.foodOrder.status ?? '',
                          style: const TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${provider.foodOrder.itemCount ?? 0} Items',
                          style: const TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
