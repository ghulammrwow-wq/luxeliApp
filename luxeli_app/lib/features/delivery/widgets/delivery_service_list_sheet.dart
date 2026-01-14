import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_service_card.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_confirm_request_sheet.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader and BookingStepIndicator
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class DeliveryServiceListSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryProvider>(context);

    final filteredItems = provider.menuItems.where((item) {
      final matchesRestaurant =
          item.restaurantId ==
          (provider.selectedRestaurantId ?? provider.restaurants.first['id']);
      final matchesCategory =
          provider.selectedCategory == "Popular" ||
          item.category == provider.selectedCategory;
      final matchesSearch =
          provider.searchText.isEmpty ||
          item.name.toLowerCase().contains(provider.searchText.toLowerCase());
      return matchesRestaurant && matchesCategory && matchesSearch;
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Order delivery"),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Select items",
                    subtitle: "Choose your favorite dishes from the menu.",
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
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F7F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value:
                    provider.selectedRestaurantId ??
                    provider.restaurants.first['id'],
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF333333),
                ),
                items: provider.restaurants.map((rest) {
                  return DropdownMenuItem<String>(
                    value: rest['id'],
                    child: Text(
                      rest['name']!,
                      style: const TextStyle(
                        fontFamily: "Fustat",
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111111),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) provider.selectRestaurant(val);
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => provider.toggleSearch(),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7F8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, size: 24, color: Color(0xFF333333)),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryList(DeliveryProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: provider.categories.map((cat) {
          final isSelected = provider.selectedCategory == cat;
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
                  color: isSelected
                      ? const Color(0xFF0B2F64)
                      : const Color(0xFFF6F7F8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: "Fustat",
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF666666),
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
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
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
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B2F64),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "${provider.cartCount}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: "Fustat",
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            "Items selected",
            style: TextStyle(
              fontSize: 14,
              fontFamily: "Fustat",
              fontWeight: FontWeight.w600,
              color: Color(0xFF666666),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 150,
            child: CustomButton(
              onPressed: () {
                Navigator.pop(context);
                DeliveryConfirmRequestSheet.show(context);
              },
              label: "Continue",
            ),
          ),
        ],
      ),
    );
  }
}
