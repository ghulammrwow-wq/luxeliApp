import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_filter_dialog.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_list.dart';
import 'package:luxeli_app/features/activities/views/activity_detail_modal.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/core/constants/app_images.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final qrProvider = Provider.of<QRScannerProvider>(context, listen: false);
    final housekeepingProvider = Provider.of<HousekeepingProvider>(context);

    // Fetch requests if not already initialized
    if (!housekeepingProvider.isInitialized &&
        !housekeepingProvider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        housekeepingProvider.fetchRequests(
          roomId: qrProvider.scannedRoom?.roomId,
          partnerId: qrProvider.scannedRoom?.partnerId,
        );
      });
    }

    // Filter for activity requests
    final activityRequests = housekeepingProvider.requests
        .where((r) => r.serviceType.toLowerCase() == 'activity')
        .toList();
    final hasRequests = activityRequests.isNotEmpty;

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
              onBack: () {
                housekeepingProvider.resetInitialization();
                Navigator.of(context).pop();
              },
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
                            child: GestureDetector(
                              onTap: () {
                                CustomFilterDialog.show(context);
                              },
                              child: const CustomSvgIcon(
                                assetPath: AppSvgIcons.filterVertical,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: housekeepingProvider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : hasRequests
                          ? HousekeepingList(requests: activityRequests)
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
            // In activities_screen.dart, the original code had a grid of activities.
            // For simplicity and to match the template, we'll keep the list view
            // and make "Add new request" show the detail/join flow or a specialized activity picker.
            // For now, let's just show an info message or a simple detail modal of a default activity.
            showDialog(
              context: context,
              builder: (ctx) => const ActivityDetailModal(
                image: 'assets/images/onboarding/activity1.jpg',
                name: 'Beach Yoga',
                description:
                    'Start your day with a peaceful yoga session by the sea.',
              ),
            );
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
            style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E)),
          ),
        ],
      ),
    );
  }
}
