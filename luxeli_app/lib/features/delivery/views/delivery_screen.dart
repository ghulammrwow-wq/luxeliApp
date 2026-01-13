import 'dart:math';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';

class ItemsNeededSheet extends StatefulWidget {
  final String serviceTitle;

  const ItemsNeededSheet({super.key, required this.serviceTitle});

  @override
  State<ItemsNeededSheet> createState() => _ItemsNeededSheetState();
}

class _ItemsNeededSheetState extends State<ItemsNeededSheet> {
  final List<String> categories = ['All', 'Bathroom', 'Bedroom', 'Kitchen'];
  int selectedCategory = 0;
  final List<_Item> items = List.generate(
    8,
    (i) => _Item(
      title: [
        'Electric Kettle',
        'Extra Pillow',
        'Scissors',
        'Trash Bin',
        'Towels',
        'Iron',
        'Hair Dryer',
        'Shampoo',
      ][i % 8],
      subtitle: [
        'Enjoy a warm drink anytime during your stay.',
        'Add more comfort to your bed with an extra soft pillow.',
        'Useful for opening packages or quick personal use.',
        'Keep your room clean and tidy with an extra bin.',
        'Soft and absorbent towels for your use.',
        'Perfect for quick touch-ups.',
        'Dry hair fast with this compact dryer.',
        'Essentials for a fresh shower.',
      ][i % 8],
      imageUrl: 'https://via.placeholder.com/200?text=Item+${i + 1}',
    ),
  );
  final Map<int, int> selected = {}; // key: item index, value: quantity

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      alignment: Alignment.center,
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 44), // mirror close button spacing
                Text(
                  'Items needed',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Select the items you need for your room or stay.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 18),

            // Items label + search
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Items',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(icon: const Icon(Icons.search), onPressed: () {}),
              ],
            ),

            const SizedBox(height: 8),
            // Categories
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final bool active = i == selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.grey.shade200
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        categories[i],
                        style: TextStyle(
                          color: active ? Colors.black : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Grid of item cards
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 220,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, idx) {
                  final it = items[idx];
                  final isSelected = selected.containsKey(idx);
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(8),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // make the whole card tappable to open details
                        InkWell(
                          onTap: () async {
                            // open detail modal and wait for a quantity to be returned
                            final result = await showModalBottomSheet<int>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => _ItemDetailModal(
                                item: it,
                                initialQty: selected[idx] ?? 1,
                              ),
                            );
                            if (result != null && result > 0) {
                              setState(() {
                                selected[idx] = result;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Image area
                                SizedBox(
                                  height: 100,
                                  width: double.infinity,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      it.imageUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  it.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Expanded(
                                  child: Text(
                                    it.subtitle,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Add / count button
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  selected.remove(idx);
                                } else {
                                  selected[idx] = 1;
                                }
                              });
                            },
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: isSelected
                                  ? Colors.blue
                                  : Colors.white,
                              child: Icon(
                                isSelected ? Icons.check : Icons.add,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                        if (isSelected)
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                '${selected[idx]} x',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom action bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    '${selected.length} Items selected',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () async {
                            final result = await showModalBottomSheet<bool>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => ConfirmRequestModal(
                                serviceTitle: widget.serviceTitle,
                                selected: Map<int, int>.from(selected),
                                items: items,
                              ),
                            );

                            if (result == true) {
                              // Confirmation modal handled adding the request and navigation
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo[900],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Request items'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item {
  final String title;
  final String subtitle;
  final String imageUrl;
  _Item({required this.title, required this.subtitle, required this.imageUrl});
}

class _ItemDetailModal extends StatefulWidget {
  final _Item item;
  final int initialQty;

  const _ItemDetailModal({required this.item, this.initialQty = 1});

  @override
  State<_ItemDetailModal> createState() => _ItemDetailModalState();
}

class _ItemDetailModalState extends State<_ItemDetailModal> {
  late int qty;

  @override
  void initState() {
    super.initState();
    qty = widget.initialQty;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 44),
                Text(
                  widget.item.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(widget.item.imageUrl, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.item.subtitle,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Quantity',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: qty > 1 ? () => setState(() => qty--) : null,
                      ),
                      Text(
                        '$qty',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => qty++),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(qty),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 14,
                  ),
                ),
                child: const Text('Add to request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Confirm request modal — shows selected items and delivery details, allows sending the request
class ConfirmRequestModal extends StatefulWidget {
  final String serviceTitle;
  final Map<int, int> selected; // item index -> qty
  // ignore: library_private_types_in_public_api
  final List<_Item> items;

  const ConfirmRequestModal({
    super.key,
    required this.serviceTitle,
    required this.selected,
    required this.items,
  });

  @override
  State<ConfirmRequestModal> createState() => _ConfirmRequestModalState();
}

class _ConfirmRequestModalState extends State<ConfirmRequestModal> {
  late Map<int, int> selected;
  String deliveryMethod = 'Drop at door';
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String priority = 'Normal';

  @override
  void initState() {
    super.initState();
    selected = Map<int, int>.from(widget.selected);
    startTime = TimeOfDay.now();
    endTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  }

  Future<void> _pickTime(bool isStart) async {
    final t = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (startTime ?? TimeOfDay.now())
          : (endTime ?? TimeOfDay.now()),
    );
    if (t != null) setState(() => isStart ? startTime = t : endTime = t);
  }

  void _sendRequest() {
    try {
      // Build items map
      final Map<String, int> itemsMap = {};
      selected.forEach((idx, qty) {
        final it = widget.items[idx];
        itemsMap[it.title] = qty;
      });

      final random = Random();
      final String requestId = (random.nextInt(90000) + 10000).toString();

      final notes =
          'Method: $deliveryMethod; Window: ${startTime?.format(context) ?? ''} - ${endTime?.format(context) ?? ''}; Priority: $priority';

      final qrProvider = Provider.of<QRScannerProvider>(context, listen: false);

      final roomId = qrProvider.scannedRoom?.roomId;
      final partnerId = qrProvider.scannedRoom?.partnerId;
      final roomName = qrProvider.scannedRoom?.roomName;
      final guestName = qrProvider.assignedGuest?.guestName;
      final guestPhone = qrProvider.assignedGuest?.guestPhone;

      final newRequest = HousekeepingRequest(
        id: requestId,
        serviceType: widget.serviceTitle.isEmpty
            ? 'Items needed'
            : widget.serviceTitle,
        requestTime: DateTime.now(),
        items: itemsMap,
        notes: notes,
        roomId: roomId,
        partnerId: partnerId,
        roomName: roomName,
        guestName: guestName,
        guestPhone: guestPhone,
      );

      Provider.of<HousekeepingProvider>(context, listen: false)
          .addRequest(newRequest)
          .then((_) {
            if (context.mounted) {
              // Close modal and the underlying items sheet, then navigate to the service screen so user sees the new request
              Navigator.of(context).pop(); // close confirm modal
              Navigator.of(context).pop(); // close items sheet

              Navigator.of(context).pushNamed(AppRoutes.housekeeping);

              CustomFlushbar.showSuccess(
                context,
                title: 'Success',
                message: 'Request sent successfully',
                duration: const Duration(seconds: 2),
              );
            }
          })
          .catchError((e) {
            if (context.mounted) {
              final provider = Provider.of<HousekeepingProvider>(
                context,
                listen: false,
              );
              CustomFlushbar.showError(
                context,
                title: 'Request Failed',
                message:
                    provider.error ??
                    e.toString().replaceFirst('Exception: ', ''),
              );
            }
          });
    } catch (e) {
      debugPrint('Error preparing request: $e');
      CustomFlushbar.showError(
        context,
        title: 'Error',
        message: 'Failed to send request: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 44),
                Text(
                  'Confirm request',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Please review your selected items and delivery details before confirming your request.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Items list
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: selected.keys.map((idx) {
                  final it = widget.items[idx];
                  final qty = selected[idx] ?? 1;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            it.imageUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                it.subtitle,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: qty > 1
                                  ? () =>
                                        setState(() => selected[idx] = qty - 1)
                                  : null,
                            ),
                            Text(
                              qty.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () =>
                                  setState(() => selected[idx] = qty + 1),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  setState(() => selected.remove(idx)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              'Delivery details',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            // Delivery method
            DropdownButtonFormField<String>(
              initialValue: deliveryMethod,
              items: [
                'Drop at door',
                'Hand to staff',
                'Pick up from desk',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) =>
                  setState(() => deliveryMethod = v ?? deliveryMethod),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Time window row
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickTime(true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          const SizedBox(width: 8),
                          Text(startTime?.format(context) ?? 'Start'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickTime(false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          const SizedBox(width: 8),
                          Text(endTime?.format(context) ?? 'End'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: priority,
              items: [
                'Normal',
                'Urgent',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => priority = v ?? priority),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selected.isEmpty ? null : _sendRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: const Color(0xFF0A3B78),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Send request',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LaundryTile extends StatelessWidget {
  const LaundryTile({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const ItemsNeededSheet(serviceTitle: 'Laundry'),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Icon(Icons.local_laundry_service, size: 28),
            const SizedBox(width: 12),
            const Text(
              'Laundry',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
