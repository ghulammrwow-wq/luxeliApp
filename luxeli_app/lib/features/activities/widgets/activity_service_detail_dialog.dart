import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';
import 'package:luxeli_app/features/activities/providers/activities_provider.dart';
import 'package:luxeli_app/features/activities/widgets/activity_confirm_request_sheet.dart'; // We will create this next
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class ActivityServiceDetailDialog extends StatelessWidget {
  const ActivityServiceDetailDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const ActivityServiceDetailDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activitiesProvider = Provider.of<ActivitiesProvider>(context);
    final activity = activitiesProvider.selectedActivityTemplate;

    if (activity == null) return const SizedBox.shrink();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingBottomSheetHeader(
              title: "Activity details",
              showProgress: false,
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 20),
            ActivityServiceDetailCard(activity: activity),
            const SizedBox(height: 24),
            CustomButton(
              onPressed: () {
                activitiesProvider.nextStep();
                Navigator.pop(context); // Close dialog
                ActivityConfirmRequestSheet.show(context);
              },
              label: "Book now",
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityServiceDetailCard extends StatelessWidget {
  final ActivityRequest activity;
  const ActivityServiceDetailCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            activity.activityImage,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 180,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 180,
              width: double.infinity,
              color: Colors.grey.shade100,
              child: const Icon(
                Icons.broken_image,
                color: Colors.grey,
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Color(0xFF9EA3A8),
                ),
                SizedBox(width: 4),
                Text(
                  "Activity Zone",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
              ],
            ),
            Text(
              "Jan 15, 2025",
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Fustat",
                color: Color(0xFF9EA3A8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          activity.activityName,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            fontFamily: "Fustat",
            color: Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          activity.activityDescription,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: "Fustat",
            color: Color(0xFF666666),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "${activity.price.toStringAsFixed(0)}\$",
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            fontFamily: "Fustat",
            color: Color(0xFF0B2F64),
          ),
        ),
      ],
    );
  }
}
