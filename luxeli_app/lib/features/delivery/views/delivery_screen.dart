import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_request_list.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_service_list_sheet.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_filter_dialog.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/core/constants/app_images.dart';

class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryProvider>(context);

    // Fetch orders if not already initialized
    if (!provider.isInitialized && !provider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.fetchRequests();
      });
    }

    const Color themeHeaderColor = Color(0xFFF6F7F8);

    return Scaffold(
      backgroundColor: themeHeaderColor,
      body: SafeArea(
        child: Column(
          children: [
            ServiceHeader(
              backTitle: "Delivery",
              title: "Food service",
              description: "Order your favorite food to your door.",
              imagePath: AppImages.deliveryHeader,
              onBack: () {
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
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : provider.requests.isNotEmpty
                          ? DeliveryRequestList(requests: provider.requests)
                          : _buildNoRequestsState(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CustomButton(
                onPressed: () => DeliveryServiceListSheet.show(context),
                label: 'Create new order',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.delivery_dining_outlined,
              size: 64,
              color: Color(0xFF9EA3A8),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "No orders yet",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFamily: "Fustat",
              color: Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Order your favorite food to your door.",
            style: TextStyle(
              fontSize: 14,
              fontFamily: "Fustat",
              color: Color(0xFF9EA3A8),
            ),
          ),
        ],
      ),
    );
  }
}
