import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_filter_dialog.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_list.dart';
import 'package:luxeli_app/features/housekeeping/widgets/add_request_options_modal.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/items_needed_provider.dart';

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
        // Sync with ItemsNeededProvider as well
        final itemsNeededProvider = Provider.of<ItemsNeededProvider>(
          context,
          listen: false,
        );
        if (qrProvider.roomToken != null) {
          housekeepingProvider.setAccessToken(qrProvider.roomToken);
          itemsNeededProvider.setAccessToken(qrProvider.roomToken);
        }
        if (qrProvider.scannedRoom?.partnerId != null) {
          itemsNeededProvider.setPartnerId(qrProvider.scannedRoom?.partnerId);
        }

        housekeepingProvider.fetchRequests(
          roomId: qrProvider.scannedRoom?.roomId,
          partnerId: qrProvider.scannedRoom?.partnerId,
        );
      });
    }

    final hasRequests = housekeepingProvider.requests.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      body: SafeArea(
        child: Column(
          children: [
            ServiceHeader(
              backTitle: "Housekeeping",
              title: "Housekeeping service",
              description: "Keep your room spotless and comfortable.",
              imagePath: AppImages.housekeepingHeader,
              onBack: () {
                housekeepingProvider.resetInitialization();
                Navigator.of(context).pop();
              },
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
                      child: RefreshIndicator(
                        onRefresh: () => housekeepingProvider.fetchRequests(
                          roomId: qrProvider.scannedRoom?.roomId,
                          partnerId: qrProvider.scannedRoom?.partnerId,
                          forceRefresh: true,
                        ),
                        color: Colors.transparent,
                        backgroundColor: Colors.transparent,
                        notificationPredicate: (notification) => true,
                        child: housekeepingProvider.isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : hasRequests
                            ? const HousekeepingList()
                            : SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.5,
                                  child: _buildNoRequestsState(),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            CustomButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddRequestOptionsModal(),
                );
              },
              label: 'Add new request',
            ),
            const SizedBox(height: 16),
          ],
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
            style: TextStyle(
              fontSize: 16,
              fontFamily: "Fustat",
              color: Color(0xFF9EA3A8),
            ),
          ),
        ],
      ),
    );
  }
}
