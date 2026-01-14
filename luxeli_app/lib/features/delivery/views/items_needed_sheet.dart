import 'package:flutter/material.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'dart:math';

class ItemsNeededSheet extends StatefulWidget {
  final String serviceTitle;
  const ItemsNeededSheet({super.key, required this.serviceTitle});

  @override
  State<ItemsNeededSheet> createState() => _ItemsNeededSheetState();
}

class _ItemsNeededSheetState extends State<ItemsNeededSheet> {
  final List<String> _items = [];
  final TextEditingController _itemController = TextEditingController();

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _itemController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _items.add(text);
        _itemController.clear();
      });
    }
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _sendRequest() {
    if (_items.isEmpty) {
      CustomFlushbar.showError(
        context,
        title: 'Error',
        message: 'Please add at least one item',
      );
      return;
    }

    final random = Random();
    final String requestId = (random.nextInt(90000) + 10000).toString();
    final qrProvider = Provider.of<QRScannerProvider>(context, listen: false);

    final newRequest = HousekeepingRequest(
      id: requestId,
      serviceType: widget.serviceTitle,
      requestTime: DateTime.now(),
      roomId: qrProvider.scannedRoom?.roomId,
      partnerId: qrProvider.scannedRoom?.partnerId,
      roomName: qrProvider.scannedRoom?.roomName,
      guestName: qrProvider.assignedGuest?.guestName,
      guestPhone: qrProvider.assignedGuest?.guestPhone,
      notes: 'Items requested: ${_items.join(", ")}',
    );

    Provider.of<HousekeepingProvider>(context, listen: false)
        .addRequest(newRequest)
        .then((_) {
          if (mounted) {
            Navigator.pop(context);
            CustomFlushbar.showSuccess(
              context,
              title: 'Success',
              message: 'Request sent successfully',
            );
          }
        })
        .catchError((e) {
          if (mounted) {
            CustomFlushbar.showError(
              context,
              title: 'Error',
              message: 'Failed to send request',
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.all(20),
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Items needed - ${widget.serviceTitle}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _itemController,
                  decoration: InputDecoration(
                    hintText: 'Add an item (e.g. Towels, Water)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onSubmitted: (_) => _addItem(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(
                  Icons.add_circle,
                  color: Color(0xFF0A3B78),
                  size: 32,
                ),
                onPressed: _addItem,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No items added yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_items[index]),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red,
                      ),
                      onPressed: () => _removeItem(index),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sendRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A3B78),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Send request',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
