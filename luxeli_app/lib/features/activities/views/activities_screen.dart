import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/activities/providers/activities_provider.dart';
import 'package:luxeli_app/features/activities/widgets/activity_request_list.dart';
import 'package:luxeli_app/features/activities/models/activity_request_model.dart';
import 'package:luxeli_app/core/constants/app_images.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // Reusing Header and Step Indicator

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activitiesProvider = Provider.of<ActivitiesProvider>(context);

    // Same color for AppBar and Header
    const Color themeHeaderColor = Color(0xFFF6F7F8);

    return Scaffold(
      backgroundColor: themeHeaderColor,
      body: SafeArea(
        child: Column(
          children: [
            ServiceHeader(
              backTitle: "Activities",
              title: "Activities service",
              description: "Experience the best local activities and tours.",
              imagePath: AppImages.activitiesHeader,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Fustat",
                              color: Color(0xFF333333),
                            ),
                          ),
                          Container(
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
                        ],
                      ),
                    ),
                    Expanded(
                      child: activitiesProvider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : activitiesProvider.requests.isNotEmpty
                          ? ActivityRequestList(
                              requests: activitiesProvider.requests,
                            )
                          : _buildNoRequestsState(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            ActivityServiceListSheet.show(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A3B78),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Add new request',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: "Fustat",
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2F4),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD9EEFB), width: 2),
            ),
            child: const CustomSvgIcon(
              assetPath: AppSvgIcons.blueSpecial,
              height: 22,
              width: 22,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No activity requests available',
            style: TextStyle(
              fontSize: 16,
              fontFamily: "Fustat",
              color: Color(0xFF9E9E9E),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityServiceListSheet extends StatefulWidget {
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
  State<ActivityServiceListSheet> createState() =>
      _ActivityServiceListSheetState();
}

class _ActivityServiceListSheetState extends State<ActivityServiceListSheet> {
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final List<ActivityRequest> mockActivities = [
      ActivityRequest(
        id: 'yoga-1',
        activityId: 'yoga-1',
        activityName: 'Beach Yoga',
        activityImage: 'assets/images/onboarding/activity1.jpg',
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
        activityImage: 'assets/images/onboarding/activity2.jpg',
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
        activityImage: 'assets/images/onboarding/activity3.jpg',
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

    return Container(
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
                  if (_isSearchVisible) ...[
                    CustomTextField(
                      label: "Search activity",
                      hintText: "Enter activity name...",
                      controller: _searchController,
                      onChanged: (val) {},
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
                        onTap: () {
                          setState(() {
                            _isSearchVisible = !_isSearchVisible;
                          });
                        },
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
                    itemCount: mockActivities.length,
                    itemBuilder: (context, index) {
                      final activity = mockActivities[index];
                      return ActivityServiceCard(
                        activity: activity,
                        onBook: () {
                          context
                              .read<ActivitiesProvider>()
                              .selectActivityTemplate(activity);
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

class ActivityServiceCard extends StatelessWidget {
  final ActivityRequest activity;
  final VoidCallback onBook;
  const ActivityServiceCard({
    super.key,
    required this.activity,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Image.asset(
                    activity.activityImage,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade100,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFBF0E0E),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      "${activity.price.toStringAsFixed(0)}\$",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Fustat",
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.activityName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Rorem ipsum dolor sit amet, consectetur adipiscing elit...",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B2F64),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const Text(
                  "Book",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
          child: Image.asset(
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Color(0xFF9EA3A8),
                ),
                const SizedBox(width: 4),
                const Text(
                  "Activity Zone",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
              ],
            ),
            const Text(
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
            color: Color(0xFF55C8F5),
          ),
        ),
      ],
    );
  }
}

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

    return Container(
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
                  Container(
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
                          child: Image.asset(
                            activity.activityImage,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 64,
                                  height: 64,
                                  color: Colors.grey.shade100,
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
                  ),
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
                  GestureDetector(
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
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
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
                        suffixIcon: const Icon(
                          Icons.access_time,
                          color: Color(0xFF333333),
                        ),
                        controller: TextEditingController(
                          text: provider.selectedTime == null
                              ? ""
                              : provider.selectedTime!.format(context),
                        ),
                        onChanged: (_) {},
                      ),
                    ),
                  ),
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
                    onPressed: () {
                      if (provider.selectedDate != null &&
                          provider.selectedTime != null) {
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
                          status: "Pending",
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );
                        provider.addRequest(newRequest).then((_) {
                          Navigator.pop(context);
                        });
                      }
                    },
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
}
