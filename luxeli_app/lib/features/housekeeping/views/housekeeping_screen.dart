import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/widgets/custom_cards.dart';
import 'package:provider/provider.dart';
import '../providers/housekeeping_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/add_request_dialog.dart';
import '../widgets/filter_dialog.dart';

class HousekeepingScreen extends StatelessWidget {
  const HousekeepingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Consumer<HousekeepingProvider>(
          builder: (context, provider, _) {
            return Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Color(0xFF1E2A4D),
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Housekeeping',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                              color: Color(0xFF1E2A4D),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Housekeeping service',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: Color(0xFF1E2A4D),
                                    fontFamily: 'Inter',
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Keep your room spotless and comfortable.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Color(0xFF7B7B7B),
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Use an existing image instead of the missing one
                          Image.asset(
                            'assets/images/onboarding/onboarding1.png',
                            width: 96,
                            height: 96,
                            fit: BoxFit.contain,
                            semanticLabel: 'Housekeeping illustration',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: Color(0xFF1E2A4D),
                              fontFamily: 'Inter',
                            ),
                          ),
                          GestureDetector(
                            onTap: () => provider.showFilterDialog(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.tune,
                                color: Color(0xFF1E2A4D),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: provider.requests.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE3F2FD),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.cleaning_services_outlined,
                                      color: Color(0xFF2196F3),
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No requests available',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      color: Color(0xFF7B7B7B),
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              itemCount: provider.requests.length,
                              itemBuilder: (context, index) {
                                final request = provider.requests[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: CustomCard(
                                    icon: Icons.cleaning_services,
                                    title: request.title,
                                    subtitle: request.description,
                                    date: request.date,
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: CustomButton(
                        text: 'Add new request',
                        onPressed: () => provider.showAddRequestDialog(),
                      ),
                    ),
                  ],
                ),
                if (provider.isAddRequestDialogVisible) ...[
                  GestureDetector(
                    onTap: () => provider.hideAddRequestDialog(),
                    child: Container(color: Colors.black54),
                  ),
                  const AddRequestDialog(),
                ],
                if (provider.isFilterDialogVisible) ...[
                  GestureDetector(
                    onTap: () => provider.hideFilterDialog(),
                    child: Container(color: Colors.black54),
                  ),
                  const FilterDialog(),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
