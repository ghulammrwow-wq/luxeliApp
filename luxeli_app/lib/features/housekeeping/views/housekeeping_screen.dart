import 'package:flutter/material.dart';
import 'package:luxeli_app/ui_components/widgets/svg_icon.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_list.dart';
import 'package:luxeli_app/features/housekeeping/widgets/add_request_options_modal.dart';
import 'package:luxeli_app/features/housekeeping/styles/housekeeping_styles.dart';
import 'package:luxeli_app/core/constants/app_icons.dart';

class HousekeepingScreen extends StatelessWidget {
  final IconData? icon;
  const HousekeepingScreen({super.key, this.icon});
  @override
  Widget build(BuildContext context) {
    final housekeepingProvider = Provider.of<HousekeepingProvider>(context);
    final hasRequests = housekeepingProvider.requests.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Housekeeping',
                        style: HousekeepingTextStyles.cleaningTypeTitle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: EdgeInsetsGeometry.only(left: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Housekeeping service',
                                style: HousekeepingTextStyles.labelText,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Keep your room spotless and comfortable.',
                                style: HousekeepingTextStyles.pendingStatusText,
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
                          child: SvgIcon(
                            assetName: AppIcons.housekeeping,
                            size: 80,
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
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: HousekeepingTextStyles.cleaningTypeTitle,
                          ),
                          Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                            child: GestureDetector(
                              onTap: () {},
                              child: SvgIcon(
                                assetName: AppIcons.filter,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: hasRequests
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
            // Show the new request options modal
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors
                  .transparent, // Make background transparent to show custom shape
              isScrollControlled:
                  true, // Allows the modal to take up more height
              builder: (context) => const AddRequestOptionsModal(),
            );
          },
          style: HousekeepingButtonStyles.elevatedButtonStyle,
          child: const Text(
            'Add new request',
            style: HousekeepingTextStyles.confirmButtonText,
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
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD), // Light blue background
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFBBDEFB), width: 2),
            ),
            child: SvgIcon(assetName: AppIcons.cleaning, size: 40),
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
