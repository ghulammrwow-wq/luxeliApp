import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';

class DeliveryDetailView extends StatelessWidget {
  final DeliveryRequest request;
  const DeliveryDetailView({super.key, required this.request});

  static void show(BuildContext context, DeliveryRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DeliveryDetailView(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryProvider>(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildRequestInfo(provider),
                    const SizedBox(height: 16),
                    _buildServiceDetails(provider),
                  ],
                ),
              ),
              _buildBottomIndicator(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Request details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: "Fustat",
              color: Colors.black,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.close, size: 24, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestInfo(DeliveryProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => provider.toggleRequestInfo(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Request info',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: "Fustat",
                      color: Colors.black87,
                    ),
                  ),
                  Icon(
                    provider.isRequestInfoExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
          if (provider.isRequestInfoExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  _InfoRow(label: 'Service', value: 'Delivery'),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'ID', value: request.id),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Request Date',
                    value: DateFormat(
                      'dd/MM/yyyy hh:mm a',
                    ).format(request.createdAt),
                  ),
                  const SizedBox(height: 12),
                  const _StatusHeader(),
                  const SizedBox(height: 8),
                  _StatusItem(
                    time: DateFormat(
                      'dd/MM/yyyy hh:mm a',
                    ).format(request.updatedAt),
                    status: request.status,
                    isPending: request.status.toLowerCase() == 'pending',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServiceDetails(DeliveryProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => provider.toggleServiceDetails(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Service details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: "Fustat",
                      color: Colors.black87,
                    ),
                  ),
                  Icon(
                    provider.isServiceDetailsExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
          if (provider.isServiceDetailsExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.restaurantName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...request.items.map(
                    (cartItem) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ItemRow(cartItem: cartItem),
                    ),
                  ),
                  const Divider(height: 32, thickness: 1),
                  _InfoRow(
                    label: 'Total Price',
                    value: '${request.totalPrice.toStringAsFixed(0)}\$',
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Schedule Date',
                    value: DateFormat(
                      'dd/MM/yyyy',
                    ).format(request.deliveryDate),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'Schedule Time', value: request.timeSlot),
                  const SizedBox(height: 24),
                  const Text(
                    'Additional Notes',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Fustat",
                      color: Colors.black54,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _NotesBox(notes: request.customerNotes),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      width: 134,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final CartItem cartItem;
  const _ItemRow({required this.cartItem});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            cartItem.item.image,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 50,
              height: 50,
              color: Colors.grey.shade200,
              child: const Icon(Icons.broken_image, size: 20),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cartItem.item.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: "Fustat",
                  color: Colors.black87,
                ),
              ),
              Text(
                'Qty: ${cartItem.quantity}',
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: "Fustat",
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Text(
          '${cartItem.total.toStringAsFixed(0)}\$',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: "Fustat",
            color: Color(0xFF00A8E8),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: "Fustat",
            color: Colors.black54,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: "Fustat",
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader();
  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Status',
          style: TextStyle(
            fontSize: 14,
            fontFamily: "Fustat",
            color: Colors.black54,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(width: 16),
      ],
    );
  }
}

class _StatusItem extends StatelessWidget {
  final String time;
  final String status;
  final bool isPending;

  const _StatusItem({
    required this.time,
    required this.status,
    required this.isPending,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            time,
            style: const TextStyle(
              fontSize: 13,
              fontFamily: "Fustat",
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isPending
                ? const Color(0xFFFFF4E6)
                : const Color(0xFFE8F5FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 13,
              fontFamily: "Fustat",
              color: isPending
                  ? const Color(0xFFFF9800)
                  : const Color(0xFF2196F3),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _NotesBox extends StatelessWidget {
  final String notes;
  const _NotesBox({required this.notes});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Text(
        notes.isEmpty ? "No additional notes." : notes,
        style: TextStyle(
          fontSize: 14,
          fontFamily: "Fustat",
          color: Colors.grey[700],
          height: 1.5,
        ),
      ),
    );
  }
}
