import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';
import 'package:luxeli_app/features/activities/providers/activities_provider.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader and BookingStepIndicator
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';

class ActivityConfirmRequestSheet extends StatelessWidget {
  const ActivityConfirmRequestSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ActivityConfirmRequestSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivitiesProvider>(context);
    final activity = provider.selectedActivityTemplate;

    if (activity == null) return const SizedBox.shrink();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.95,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request activity"),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Confirm your request details",
                    subtitle:
                        "Check your activity details and complete your request.",
                    step: 2,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),
                  _buildActivitySummaryCard(activity),
                  const SizedBox(height: 32),
                  const Text(
                    "Schedule section",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDatePicker(context, provider),
                  const SizedBox(height: 16),
                  _buildTimePicker(context, provider),
                  const SizedBox(height: 32),
                  const Text(
                    "Additional notes",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: "Note",
                    hintText: "Enter any additional notes...",
                    maxLines: 4,
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    onPressed: () =>
                        _handleSendRequest(context, provider, activity),
                    label: "Send request",
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummaryCard(ActivityRequest activity) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              activity.activityImage,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 64,
                height: 64,
                color: Colors.grey.shade100,
                child: const Icon(
                  Icons.broken_image,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.activityName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.activityDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9EA3A8),
                    fontFamily: "Fustat",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "${activity.price.toStringAsFixed(0)}\$",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              fontFamily: "Fustat",
              color: Color(0xFF55C8F5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, ActivitiesProvider provider) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime(2030),
          initialDate: provider.selectedDate ?? DateTime.now(),
        );
        if (date != null) provider.setDate(date);
      },
      child: AbsorbPointer(
        child: CustomTextField(
          label: "Date",
          hintText: "Select Date",
          suffixIcon: const Icon(
            Icons.calendar_month_outlined,
            color: Color(0xFF333333),
          ),
          controller: TextEditingController(
            text: provider.selectedDate == null
                ? ""
                : "${provider.selectedDate!.day.toString().padLeft(2, '0')}/${provider.selectedDate!.month.toString().padLeft(2, '0')}/${provider.selectedDate!.year}",
          ),
          onChanged: (_) {},
        ),
      ),
    );
  }

  Widget _buildTimePicker(BuildContext context, ActivitiesProvider provider) {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: provider.selectedTime ?? TimeOfDay.now(),
        );
        if (time != null) provider.setTime(time);
      },
      child: AbsorbPointer(
        child: CustomTextField(
          label: "Time",
          hintText: "Select Time",
          suffixIcon: const Icon(Icons.access_time, color: Color(0xFF333333)),
          controller: TextEditingController(
            text: provider.selectedTime == null
                ? ""
                : provider.selectedTime!.format(context),
          ),
          onChanged: (_) {},
        ),
      ),
    );
  }

  Future<void> _handleSendRequest(
    BuildContext context,
    ActivitiesProvider provider,
    ActivityRequest activity,
  ) async {
    if (provider.selectedDate != null && provider.selectedTime != null) {
      final qr = Provider.of<QRScannerProvider>(context, listen: false);
      final room = qr.scannedRoom;

      final newRequest = ActivityRequest(
        id: "ACT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}",
        activityId: activity.activityId,
        activityName: activity.activityName,
        activityImage: activity.activityImage,
        activityDescription: activity.activityDescription,
        price: activity.price,
        activityDate: provider.selectedDate!,
        timeSlot: provider.selectedTime!.format(context),
        customerNotes: "",
        status: "new",
        category: activity.category,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        roomName: room?.roomName,
        residentName: room?.guest?.guestName,
        service: activity.activityName,
      );
      await provider.addRequest(newRequest);
      if (!context.mounted) return;
      Navigator.pop(context);
    }
  }
}
