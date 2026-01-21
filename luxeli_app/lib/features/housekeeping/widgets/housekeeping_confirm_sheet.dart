import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_items_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_ui_provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader

class HousekeepingConfirmSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final provider = Provider.of<HousekeepingProvider>(context);
    final itemsProvider = Provider.of<HousekeepingItemsProvider>(context);
    final uiProvider = Provider.of<HousekeepingUIProvider>(context);
    final selectedItems = itemsProvider.selectedItems;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.95,
      child: Column(
        children: [
          BookingBottomSheetHeader(
            title: "Confirm request",
            onClose: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Please review your selected items and delivery details before confirming your request.",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: "Fustat",
                      color: Color(0xFF9EA3A8),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Items Section
                  _buildSection(
                    title: "Items",
                    isExpanded: uiProvider.isItemsExpanded,
                    onToggle: () => uiProvider.toggleItemsExpanded(),
                    content: Column(
                      children: selectedItems.entries.map((entry) {
                        final item = itemsProvider.availableItems.firstWhere(
                          (i) => i.id == entry.key,
                        );
                        return _buildItemRow(
                          context,
                          itemsProvider,
                          item,
                          entry.value,
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Delivery Details Section
                  _buildSection(
                    title: "Delivery details",
                    isExpanded: uiProvider.isDeliveryExpanded,
                    onToggle: () => uiProvider.toggleDeliveryExpanded(),
                    content: _buildDeliveryDetails(context, itemsProvider),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            child: CustomButton(
              onPressed: () =>
                  _handleSendRequest(context, provider, itemsProvider),
              label: "Send request",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF8A9096),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: content,
            ),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    BuildContext context,
    HousekeepingItemsProvider provider,
    HousekeepingItem item,
    int quantity,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F7F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildImage(item.imageUrl),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildCircleBtn(
                      icon: Icons.remove,
                      onTap: () => provider.updateItemQuantity(item.id, -1),
                      color: const Color(0xFFF6F7F8),
                      iconColor: const Color(0xFF8A9096),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        quantity.toString().padLeft(2, '0'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFamily: "Fustat",
                        ),
                      ),
                    ),
                    _buildCircleBtn(
                      icon: Icons.add,
                      onTap: () => provider.updateItemQuantity(item.id, 1),
                      color: const Color(0xFF1B3B61),
                      iconColor: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => provider.updateItemQuantity(item.id, -quantity),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFF1F1F1)),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline,
                size: 20,
                color: Color(0xFF8A9096),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: iconColor),
      ),
    );
  }

  Widget _buildDeliveryDetails(
    BuildContext context,
    HousekeepingItemsProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("Delivery method"),
        _buildDropdown(
          context: context,
          value: provider.deliveryMethod,
          items: ["Drop at door", "Hand to me", "Leave at reception"],
          onChanged: (val) => provider.setDeliveryMethod(val!),
        ),
        const SizedBox(height: 20),
        _buildLabel("Delivery window"),
        Row(
          children: [
            Expanded(
              child: _buildTimePicker(
                label: "Start",
                time: provider.startTime,
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: provider.startTime,
                  );
                  if (time != null) provider.setStartTime(time);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTimePicker(
                label: "End",
                time: provider.endTime,
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: provider.endTime,
                  );
                  if (time != null) provider.setEndTime(time);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildLabel("Priority"),
        _buildDropdown(
          context: context,
          value: provider.priority,
          items: ["Urgent", "Normal", "Low"],
          onChanged: (val) => provider.setPriority(val!),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontFamily: "Fustat",
          color: Color(0xFF8A9096),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required BuildContext context,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF8A9096)),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontFamily: "Fustat")),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTimePicker({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontFamily: "Fustat",
            color: Color(0xFF8A9096),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF1F1F1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Fustat",
                  ),
                ),
                const Icon(
                  Icons.access_time,
                  size: 18,
                  color: Color(0xFF111111),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSendRequest(
    BuildContext context,
    HousekeepingProvider provider,
    HousekeepingItemsProvider itemsProvider,
  ) async {
    final qrProvider = Provider.of<QRScannerProvider>(context, listen: false);
    final selectedItems = itemsProvider.selectedItems;

    // Construct Payload for Requests Management API
    final List<Map<String, dynamic>> itemsPayload = [];
    selectedItems.forEach((itemId, quantity) {
      final item = itemsProvider.availableItems.firstWhere(
        (i) => i.id == itemId,
      );
      itemsPayload.add({
        'id': item.id,
        'title': item.title,
        'quantity': quantity,
      });
    });

    final String deliveryMethod =
        itemsProvider.deliveryMethod; // e.g., Drop at door
    final String timeWindow =
        "${itemsProvider.startTime.format(context)} - ${itemsProvider.endTime.format(context)}";
    final String priority = itemsProvider.priority;

    final String roomNameVal =
        qrProvider.scannedRoom?.roomName ?? 'Unknown Room';

    // Map existing UI fields to new API structure
    final Map<String, dynamic> requestPayload = {
      'type': 'item needed', // Added for backend compatibility
      'items': itemsPayload,
      'deliveryDetails': {
        'address': '$roomNameVal ($deliveryMethod)',
        'contact': qrProvider.assignedGuest?.guestPhone ?? '',
        'preferredTime': timeWindow,
        'instructions': 'Priority: $priority',
      },
      // Pass other context data if needed by backend, merging fields
      'partnerId': qrProvider.scannedRoom?.partnerId,
      'roomId': qrProvider.scannedRoom?.roomId,
      'status': 'pending',
    };

    try {
      await provider.addItemsNeededRequest(requestPayload);

      itemsProvider.clearSelection();

      if (!context.mounted) return;

      // Close Confirm and Items Needed sheets
      Navigator.of(context).pop(); // Pops Confirm Sheet
      Navigator.of(context).pop(); // Pops Items Needed Sheet

      CustomFlushbar.showSuccess(
        context,
        title: 'Success',
        message: 'Housekeeping request sent successfully',
      );
    } catch (e) {
      if (!context.mounted) return;
      CustomFlushbar.showError(
        context,
        title: 'Error',
        message: 'Failed to send request: $e',
      );
    }
  }

  Widget _buildImage(String imageUrl) {
    // 1. Handle Base64 Image
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        return Image.memory(
          base64Decode(base64String),
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    }

    // 2. Handle Network Image with Headers (to bypass 403)
    return Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      headers: const {
        'User-Agent':
            'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Mobile Safari/537.36',
        'Accept': '*/*',
        'Referer': 'https://png.pngtree.com/',
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image Load Error for $imageUrl: $error');
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.cleaning_services, color: Colors.grey, size: 40),
      ),
    );
  }
}
