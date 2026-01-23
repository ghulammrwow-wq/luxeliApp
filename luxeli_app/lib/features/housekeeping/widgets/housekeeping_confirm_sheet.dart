import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_shared_widgets.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_items_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/items_needed_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';

class HousekeepingConfirmSheet extends StatefulWidget {
  const HousekeepingConfirmSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const HousekeepingConfirmSheet(),
    );
  }

  @override
  State<HousekeepingConfirmSheet> createState() =>
      _HousekeepingConfirmSheetState();
}

class _HousekeepingConfirmSheetState extends State<HousekeepingConfirmSheet> {
  final TextEditingController _notesController = TextEditingController();

  Future<void> _submitRequest() async {
    final hkProvider = context.read<HousekeepingItemsProvider>();
    final itemsProvider = context.read<ItemsNeededProvider>();
    final partnerId =
        itemsProvider.partnerId; // Assuming partnerId is stored here or similar

    if (hkProvider.selectedItems.isEmpty) return;

    // Construct the payload
    // Adjust this to match your backend API requirements
    final itemsList = hkProvider.selectedItems.entries.map((e) {
      return {"itemId": e.key, "quantity": e.value};
    }).toList();

    final requestData = {
      "partnerId": partnerId,
      "items": itemsList,
      "notes": _notesController.text,
      "serviceType": "Items Needed", // or "amenity_request"
      "status": "Pending",
      // Add other fields from hkProvider like priority, deliveryMethod etc if needed
    };

    try {
      await itemsProvider.createRequest(requestData);
      if (!mounted) return;
      Navigator.pop(context); // Close confirm sheet
      Navigator.pop(context); // Close items list sheet
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request sent successfully!')),
      );
      hkProvider.clearSelection();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error sending request: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hkProvider = context.watch<HousekeepingItemsProvider>();
    final itemsProvider = context.watch<ItemsNeededProvider>();

    // Map selected IDs back to Item objects
    final selectedItemsList = hkProvider.selectedItems.entries.map((entry) {
      final item = hkProvider.availableItems.firstWhere(
        (i) => i.id == entry.key,
        orElse: () => throw Exception("Item not found"), // Should handle safely
      );
      return {'item': item, 'quantity': entry.value};
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Confirm Request"),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Check items",
                    subtitle: "Review your selected items.",
                    step: 2,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),

                  // List Selected Items
                  ...selectedItemsList.map((entry) {
                    final item = entry['item'] as dynamic;
                    final quantity = entry['quantity'] as int;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFF1F1F1)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item.imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.broken_image,
                                  size: 20,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontFamily: "Fustat",
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Text(
                            "x$quantity",
                            style: const TextStyle(
                              fontFamily: "Fustat",
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF0A3B78),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 24),
                  const Text(
                    "Additional Notes",
                    style: TextStyle(
                      fontFamily: "Fustat",
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _notesController,
                    hintText: "Enter any special instructions...",
                    maxLines: 3,
                  ),

                  const SizedBox(height: 32),
                  CustomButton(
                    onPressed: _submitRequest,
                    label: "Submit Request",
                    isLoading: itemsProvider.isLoading,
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
}
