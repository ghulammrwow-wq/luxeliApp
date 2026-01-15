import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';
import 'package:luxeli_app/features/activities/providers/activities_provider.dart';
import 'package:luxeli_app/features/activities/widgets/activity_service_card.dart';
import 'package:luxeli_app/features/activities/widgets/activity_service_detail_dialog.dart'; // We will create this next
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader and BookingStepIndicator
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';

class ActivityServiceListSheet extends StatelessWidget {
  const ActivityServiceListSheet({super.key});

  static void show(BuildContext context) {
    context.read<ActivitiesProvider>().resetFlow();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ActivityServiceListSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivitiesProvider>(context);

    // Mock activities - Should ideally come from provider, but keeping current logic for now
    final List<ActivityRequest> mockActivities = [
      ActivityRequest(
        id: 'yoga-1',
        activityId: 'yoga-1',
        activityName: 'Beach Yoga',
        activityImage:
            'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&w=800',
        activityDescription:
            'Start your day with a peaceful yoga session by the sea.',
        price: 25.0,
        activityDate: DateTime.now(),
        timeSlot: '08:00 AM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ActivityRequest(
        id: 'tour-1',
        activityId: 'tour-1',
        activityName: 'City Heritage Tour',
        activityImage:
            'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&w=800',
        activityDescription:
            'Discover the rich history and culture of the city.',
        price: 45.0,
        activityDate: DateTime.now(),
        timeSlot: '10:00 AM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ActivityRequest(
        id: 'surf-1',
        activityId: 'surf-1',
        activityName: 'Surfing Lesson',
        activityImage:
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&w=800',
        activityDescription:
            'Learn to ride the waves with professional instructors.',
        price: 60.0,
        activityDate: DateTime.now(),
        timeSlot: '02:00 PM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    final filteredActivities = mockActivities.where((activity) {
      return provider.searchText.isEmpty ||
          activity.activityName.toLowerCase().contains(
            provider.searchText.toLowerCase(),
          );
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request activity"),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Choose your activity",
                    subtitle:
                        "Browse our available options and pick the one that suits your needs.",
                    step: 1,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),

                  if (provider.isSearchVisible) ...[
                    CustomTextField(
                      label: "Search activity",
                      hintText: "Enter activity name...",
                      onChanged: (val) => provider.setSearchText(val),
                    ),
                    const SizedBox(height: 16),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Activities",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: "Fustat",
                          color: Color(0xFF111111),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => provider.toggleSearch(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF6F7F8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.search,
                            size: 20,
                            color: Color(0xFF333333),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: filteredActivities.length,
                    itemBuilder: (context, index) {
                      final activity = filteredActivities[index];
                      return ActivityServiceCard(
                        activity: activity,
                        onBook: () {
                          provider.selectActivityTemplate(activity);
                          Navigator.pop(context);
                          ActivityServiceDetailDialog.show(context);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
