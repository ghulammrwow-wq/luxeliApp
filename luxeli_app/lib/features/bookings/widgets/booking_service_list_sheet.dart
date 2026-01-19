import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_setting_provider.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_card.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_detail_dialog.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingServiceListSheet extends StatefulWidget {
  const BookingServiceListSheet({super.key});

  static void show(BuildContext context) {
    context.read<BookingProvider>().resetFlow();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const BookingServiceListSheet(),
    );
  }

  @override
  State<BookingServiceListSheet> createState() =>
      _BookingServiceListSheetState();
}

class _BookingServiceListSheetState extends State<BookingServiceListSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final qrProvider = context.read<QRScannerProvider>();
      final settingProvider = context.read<BookingSettingProvider>();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        settingProvider.setAccessToken(token);
      }

      final partnerId = qrProvider.scannedRoom?.partnerId;
      if (partnerId != null) {
        settingProvider.setPartnerId(partnerId);
        settingProvider.fetchServices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BookingProvider>(context);
    final settingProvider = Provider.of<BookingSettingProvider>(context);
    final filteredServices = settingProvider.filteredServices;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request service"),
          Expanded(
            child: settingProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : settingProvider.error != null
                ? Center(
                    child: Text(
                      'Error: ${settingProvider.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BookingStepIndicator(
                          title: "Choose your service",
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

                        if (provider.isSearchVisible) ...[
                          CustomTextField(
                            label: "Search service",
                            hintText: "Enter service name...",
                            onChanged: (val) =>
                                settingProvider.setSearchText(val),
                          ),
                          const SizedBox(height: 16),
                        ],

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Services",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                fontFamily: "Fustat",
                                color: Color(0xFF111111),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => provider.toggleSearch(),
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
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: settingProvider.categories.map((
                              category,
                            ) {
                              return GestureDetector(
                                onTap: () =>
                                    settingProvider.setCategory(category),
                                child: _buildCategoryChip(
                                  category,
                                  settingProvider.activeCategory == category,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (filteredServices.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text("No services found"),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredServices.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.72,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                            itemBuilder: (_, index) {
                              return BookingServiceCard(
                                booking: filteredServices[index],
                                onBook: () {
                                  provider.setSelectedBookingTemplate(
                                    filteredServices[index],
                                  );
                                  Navigator.pop(context);
                                  BookingServiceDetailDialog.show(context);
                                },
                              );
                            },
                          ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFF1F1F1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontFamily: "Fustat",
          color: isSelected ? const Color(0xFF111111) : const Color(0xFF666666),
        ),
      ),
    );
  }
}
