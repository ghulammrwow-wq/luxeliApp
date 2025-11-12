import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_list.dart';
import 'package:luxeli_app/features/housekeeping/widgets/add_request_options_modal.dart';
import 'package:luxeli_app/features/housekeeping/styles/housekeeping_styles.dart';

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
            // Top Header Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withAlpha(25),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () {
                            // Handle back button press
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Housekeeping',
                        style: HousekeepingTextStyles.pageTitle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Housekeeping service',
                              style: HousekeepingTextStyles.cardTitle,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Keep your room spotless and comfortable.',
                              style: HousekeepingTextStyles.serviceDescription,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Housekeeping illustration image or icon
                      Flexible(
                        flex: 1,
                        child: Container(
                          height: 80,
                          alignment: Alignment.centerRight,
                          child: icon != null
                              ? Container(
                                  height: 80,
                                  width: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withAlpha(25),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      icon,
                                      size: 44,
                                      color: const Color(0xFF0A3B78),
                                    ),
                                  ),
                                )
                              : Image.asset(
                                  'assets/images/logo.png',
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
            const SizedBox(height: 24),

            // Requests Section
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
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: HousekeepingTextStyles.sectionTitle,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withAlpha(25),
                                  spreadRadius: 1,
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.filter_list),
                              onPressed: () {
                                // Handle filter button press
                              },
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
            child: const Icon(
              Icons
                  .shopping_bag_outlined, // Or a more specific housekeeping icon
              size: 40,
              color: Color(0xFF2196F3), // Blue icon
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
