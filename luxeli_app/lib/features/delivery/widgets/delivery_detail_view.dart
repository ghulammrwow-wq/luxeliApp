import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';

class DeliveryDetailView extends StatefulWidget {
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
  State<DeliveryDetailView> createState() => _DeliveryDetailViewState();
}

class _DeliveryDetailViewState extends State<DeliveryDetailView> {
  bool isRequestInfoExpanded = true;
  bool isServiceDetailsExpanded = true;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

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
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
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
                        child: const Icon(
                          Icons.close,
                          size: 24,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Request Info Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                isRequestInfoExpanded = !isRequestInfoExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    isRequestInfoExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isRequestInfoExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Column(
                                children: [
                                  _buildInfoRow('Service', 'Delivery'),
                                  const SizedBox(height: 12),
                                  _buildInfoRow('ID', request.id),
                                  const SizedBox(height: 12),
                                  _buildInfoRow(
                                    'Request Date',
                                    DateFormat(
                                      'dd/MM/yyyy hh:mm a',
                                    ).format(request.createdAt),
                                  ),
                                  const SizedBox(height: 12),
                                  const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                  ),
                                  const SizedBox(height: 8),
                                  _buildStatusItem(
                                    DateFormat(
                                      'dd/MM/yyyy hh:mm a',
                                    ).format(request.updatedAt),
                                    request.status,
                                    request.status.toLowerCase() == 'pending',
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Service Details Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                isServiceDetailsExpanded =
                                    !isServiceDetailsExpanded;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    isServiceDetailsExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isServiceDetailsExpanded)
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
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _buildItemRow(cartItem),
                                    ),
                                  ),
                                  const Divider(height: 32, thickness: 1),
                                  _buildInfoRow(
                                    'Total Price',
                                    '${request.totalPrice.toStringAsFixed(0)}\$',
                                  ),
                                  const SizedBox(height: 12),
                                  _buildInfoRow(
                                    'Schedule Date',
                                    DateFormat(
                                      'dd/MM/yyyy',
                                    ).format(request.deliveryDate),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildInfoRow(
                                    'Schedule Time',
                                    request.timeSlot,
                                  ),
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
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey[200]!,
                                      ),
                                    ),
                                    child: Text(
                                      request.customerNotes.isEmpty
                                          ? "No additional notes."
                                          : request.customerNotes,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: "Fustat",
                                        color: Colors.grey[700],
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Indicator
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                width: 134,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemRow(CartItem cartItem) {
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

  Widget _buildInfoRow(String label, String value) {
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

  Widget _buildStatusItem(String time, String status, bool isPending) {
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
