import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_service_card.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_confirm_request_sheet.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeliveryServiceListSheet extends StatefulWidget {
  const DeliveryServiceListSheet({super.key});

  static void show(BuildContext context) {
    context.read<DeliveryProvider>().resetFlow();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const DeliveryServiceListSheet(),
    );
  }

  @override
  State<DeliveryServiceListSheet> createState() =>
      _DeliveryServiceListSheetState();
}

class _DeliveryServiceListSheetState extends State<DeliveryServiceListSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final qrProvider = context.read<QRScannerProvider>();
      final provider = context.read<DeliveryProvider>();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        provider.setAccessToken(token);
      }

      final partnerId = qrProvider.scannedRoom?.partnerId;
      if (partnerId != null) {
        provider.setPartnerId(partnerId);
        provider.fetchDeliveryRequests();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryProvider>(context);
    final filteredItems = provider.filteredItems;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request food"),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.error != null
                ? Center(
                    child: Text(
                      'Error: ${provider.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BookingStepIndicator(
                          title: "Order your meal",
                          subtitle:
                              "Browse restaurant menus and add your favorite dishes.",
                          step: 1,
                        ),
                        const SizedBox(height: 24),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF1F1F1),
                        ),
                        const SizedBox(height: 24),

                        _buildRestaurantAndSearchRow(provider),

                        if (provider.isSearchVisible) ...[
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: "Search menu",
                            hintText: "Enter dish name...",
                            onChanged: (val) => provider.setSearchText(val),
                          ),
                        ],

                        const SizedBox(height: 24),
                        _buildCategoryList(provider),

                        const SizedBox(height: 24),
                        if (filteredItems.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text("No items found"),
                            ),
                          )
                        else
                          _buildItemGrid(filteredItems),
                      ],
                    ),
                  ),
          ),
          if (provider.cartCount > 0) _buildBottomSummary(context, provider),
        ],
      ),
    );
  }

  Widget _buildRestaurantAndSearchRow(DeliveryProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          "Food",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: "Fustat",
            color: Color(0xFF111111),
          ),
        ),
        Row(
          children: [

            // Only show restaurant dropdown if we actually have restaurants data
            // For now provider.restaurants is hardcoded, but if we fetch data, we might need to update this logic
            if (provider.restaurants.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFF1F1F1)),
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value:
                        provider.selectedRestaurantId ??
                        provider.restaurants.first['id'],
                    icon: const Icon(
                      size: 18,
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF333333),
                    ),
                    items: provider.restaurants.map((rest) {
                      return DropdownMenuItem<String>(
                        value: rest['id'],
                        child: Text(
                          rest['name']!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: "Fustat",
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF111111),
                          ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                border: Border.all(color: Color(0xFFF1F1F1)),
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value:
                      provider.selectedRestaurantId ??
                      provider.restaurants.first['id'],
                  icon: const Icon(
                    size: 18,
                    Icons.keyboard_arrow_down,
                    color: Color(0xFF333333),
                  ),
                  items: provider.restaurants.map((rest) {
                    return DropdownMenuItem<String>(
                      value: rest['id'],
                      child: Text(
                        rest['name']!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: "Fustat",
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,

                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) provider.selectRestaurant(val);
                    },
                  ),
                ),
              ),
            const SizedBox(width: 12),

            GestureDetector(
              onTap: () => provider.toggleSearch(),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFF1F1F1)),
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.search,
                  size: 22,
                  color: Color(0xFF333333),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryList(DeliveryProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: provider.categories.map((cat) {
          final isSelected = provider.activeCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => provider.setCategory(cat),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black12 : const Color(0xFFF6F7F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: "Fustat",
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isSelected ? Colors.black : const Color(0xFF666666),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildItemGrid(List<dynamic> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 0.72,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return DeliveryServiceCard(item: items[index]);
      },
    );
  }

  Widget _buildBottomSummary(BuildContext context, DeliveryProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  "X${provider.cartCount}",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                  ),
                ),
              ),
              const Text(
                "Items",
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: "Fustat",
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),

          Expanded(
            child: CustomButton(
              onPressed: () {
                Navigator.pop(context);
                DeliveryConfirmRequestSheet.show(context);
              },
              label: "Request items",
            ),
          ),
        ],
      ),
    );
  }
}
