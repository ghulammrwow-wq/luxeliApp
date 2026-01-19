import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_items_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/items_needed_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_item_card.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_confirm_sheet.dart';

class ItemsNeededSheet extends StatefulWidget {
  final String serviceTitle;
  const ItemsNeededSheet({super.key, required this.serviceTitle});

  static void show(BuildContext context, String title) {
    context.read<HousekeepingItemsProvider>().clearSelection();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ItemsNeededSheet(serviceTitle: title),
    );
  }

  @override
  State<ItemsNeededSheet> createState() => _ItemsNeededSheetState();
}

class _ItemsNeededSheetState extends State<ItemsNeededSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchItems();
    });
  }

  Future<void> _fetchItems() async {
    final itemsNeededProvider = context.read<ItemsNeededProvider>();
    final housekeepingItemsProvider = context.read<HousekeepingItemsProvider>();

    await itemsNeededProvider.fetchItems();

    // Update the housekeeping provider with fetched items
    housekeepingItemsProvider.setAvailableItems(itemsNeededProvider.items);
  }

  @override
  Widget build(BuildContext context) {
    final itemsNeededProvider = context.watch<ItemsNeededProvider>();

    // Use the housekeeping provider for UI state (selection, filtering)
    final housekeepingProvider = context.watch<HousekeepingItemsProvider>();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          BookingBottomSheetHeader(
            title: "Items needed",
            onClose: () => Navigator.pop(context),
          ),
          if (itemsNeededProvider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (itemsNeededProvider.error != null)
            Expanded(
              child: Center(
                child: Text(
                  'Error: ${itemsNeededProvider.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Request items",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Fustat",
                        color: Color(0xFF111111),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Select the items you need for your room comfort.",
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: "Fustat",
                        color: Color(0xFF9EA3A8),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Search Bar
                    CustomTextField(
                      hintText: "Search items...",
                      suffixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF9EA3A8),
                      ),
                      onChanged: (val) =>
                          housekeepingProvider.setSearchText(val),
                    ),
                    const SizedBox(height: 24),

                    // Categories
                    _buildCategoryList(housekeepingProvider),
                    const SizedBox(height: 24),

                    // Items Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.8,
                          ),
                      itemCount: housekeepingProvider.filteredItems.length,
                      itemBuilder: (context, index) {
                        return HousekeepingItemCard(
                          item: housekeepingProvider.filteredItems[index],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

          // Bottom Summary
          if (!itemsNeededProvider.isLoading &&
              housekeepingProvider.totalItemCount > 0)
            _buildBottomSummary(context, housekeepingProvider),
        ],
      ),
    );
  }

  Widget _buildCategoryList(HousekeepingItemsProvider provider) {
    if (provider.categories.isEmpty) return const SizedBox();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: provider.categories.map((cat) {
          final isSelected = provider.activeCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => provider.setCategory(cat),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0A3B78)
                      : const Color(0xFFF6F7F8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: "Fustat",
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF8A9096),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomSummary(
    BuildContext context,
    HousekeepingItemsProvider provider,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F1F1))),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "X${provider.totalItemCount.toString().padLeft(2, '0')} Items",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: "Fustat",
                  color: Color(0xFF111111),
                ),
              ),
              const Text(
                "Selected",
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: "Fustat",
                  color: Color(0xFF9EA3A8),
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: CustomButton(
              onPressed: () {
                HousekeepingConfirmSheet.show(context);
              },
              label: "Request items",
            ),
          ),
        ],
      ),
    );
  }
}
