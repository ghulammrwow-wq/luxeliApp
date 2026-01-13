import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/arrow_back_button.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_filter_dialog.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_list.dart';
import 'package:luxeli_app/features/housekeeping/widgets/add_request_options_modal.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';

import 'package:luxeli_app/core/constants/app_images.dart';

class HousekeepingScreen extends StatelessWidget {
  final IconData? icon;
  const HousekeepingScreen({super.key, this.icon});
  @override
  Widget build(BuildContext context) {
    final qrProvider = Provider.of<QRScannerProvider>(context, listen: false);
    final housekeepingProvider = Provider.of<HousekeepingProvider>(context);

    // Fetch requests if not already initialized for this session
    if (!housekeepingProvider.isInitialized &&
        !housekeepingProvider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        housekeepingProvider.fetchRequests(
          roomId: qrProvider.scannedRoom?.roomId,
          partnerId: qrProvider.scannedRoom?.partnerId,
        );
      });
    }

    final hasRequests = housekeepingProvider.requests.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      appBar: AppBar(
        title: const Text("Housekeeping"),
        titleSpacing: 0,
        leading: Center(
          child: CustomBackButton(
            onPressed: () {
              // Reset initialized state so it refetches next time we enter (if needed)
              housekeepingProvider.resetInitialization();
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Housekeeping service',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: "Fustat",
                                  color: Color(0xFF666666),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Keep your room spotless and comfortable.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: "Fustat",
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Flexible(
                        flex: 1,
                        child: Container(
                          height: 80,
                          alignment: Alignment.centerRight,
                          child: Image.asset(
                            AppImages.housekeeping,
                            height: 80,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFF6F7F8))),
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
                          ? const HousekeepingList()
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
            showDialog(
              context: context,
              builder: (context) => const AddRequestOptionsModal(),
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
            child: CustomSvgIcon(
              assetPath: AppSvgIcons.blueCleaningBucket,
              height: 22,
              width: 22,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No requests available',
            style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E)),
          ),
        ],
      ),
    );
  }
}
