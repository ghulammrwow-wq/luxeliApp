import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/request_model.dart';
import '../providers/request_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_detail_view.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_detail_view.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_detail_view.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;

  const RequestCard({super.key, required this.request});

  /// Convert RequestModel to HousekeepingRequest for housekeeping requests
  HousekeepingRequest _convertToHousekeepingRequest(RequestModel request) {
    return HousekeepingRequest(
      id: request.id,
      serviceType: request.requestTypeDetail ?? 'Standard cleaning',
      requestTime: request.date,
      status: request.statusText,
      notes: 'Request type: ${request.requestTypeDetail ?? "Standard cleaning"}',
    );
  }

  /// Convert RequestModel to DeliveryRequest for delivery requests
  DeliveryRequest _convertToDeliveryRequest(RequestModel request) {
    return DeliveryRequest(
      id: request.id,
      restaurantName: request.requestTypeDetail ?? 'Restaurant',
      items: [], // You'll need to populate this based on your data
      totalPrice: 0.0, // You'll need to populate this based on your data
      createdAt: request.date,
      updatedAt: request.date,
      status: request.statusText,
      customerNotes: 'Request type: ${request.requestTypeDetail ?? "Delivery"}',
      deliveryDate: request.date,
      timeSlot: 'Standard', // Default time slot
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = request.getDetailsMap();
    final firstDetailKey = details.isNotEmpty ? details.keys.first : 'Date';
    final firstDetailValue = details.isNotEmpty ? details.values.first : '';

    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _getIconBackgroundColor(),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_getIcon(), size: 20, color: _getIconColor()),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.typeText,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'ID : ${request.id}',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.black.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusBackgroundColor(),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusBordorColor(), // black border
                      width: 1, // border thickness
                    ),
                  ),
                  child: Text(
                    request.statusText,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: _getStatusTextColor(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          DateFormat('MMM').format(request.date),
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                        SizedBox(width: 25),
                        Text(
                          firstDetailKey,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          DateFormat('dd').format(request.date),
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.black54,
                          ),
                        ),
                        SizedBox(width: 30),
                        Text(
                          'Request type',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(width: 40),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm a').format(request.date),
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        firstDetailValue,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildActionButtons(context),
            SizedBox(height: 8),
            Divider(thickness: 1, color: Color(0xFFE0E0E0)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (request.type == RequestType.housekeeping) {
                final housekeepingRequest = _convertToHousekeepingRequest(request);
                HousekeepingDetailView.show(context, housekeepingRequest);
              } else if (request.type == RequestType.laundry) {
                LaundryDetailView.show(context, request);
              } else if (request.type == RequestType.delivery) {
                final deliveryRequest = _convertToDeliveryRequest(request);
                DeliveryDetailView.show(context, deliveryRequest);
              } else {
                context.read<RequestProvider>().viewRequestDetails(request.id);
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Color(0xFFE8E8E8), width: 1),
              ),
              child: Center(
                child: Text(
                  'View details',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (request.status == RequestStatus.pending) ...[
          SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                _showCancelDialog(context);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Color(0xFFEC1C2C),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    'Cancel request',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Cancel Request'),
          content: Text('Are you sure you want to cancel this request?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('No'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<RequestProvider>().cancelRequest(request.id);
              },
              child: Text(
                'Yes, Cancel',
                style: TextStyle(color: Color(0xFFEC1C2C)),
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getIcon() {
    switch (request.type) {
      case RequestType.housekeeping:
        return Icons.cleaning_services_outlined;
      case RequestType.laundry:
        return Icons.local_laundry_service_outlined;
      case RequestType.delivery:
        return Icons.delivery_dining_outlined;
      case RequestType.roomService:
        return Icons.room_service_outlined;
      case RequestType.maintenance:
        return Icons.build_outlined;
    }
  }

  Color _getIconBackgroundColor() {
    switch (request.type) {
      case RequestType.housekeeping:
        return Color(0xFFFFF5F5);
      case RequestType.laundry:
        return Color(0xFFF0F9FF);
      case RequestType.delivery:
        return Color(0xFFFFFBEB);
      default:
        return Color(0xFFF5F5F5);
    }
  }

  Color _getIconColor() {
    switch (request.type) {
      case RequestType.housekeeping:
        return Color(0xFFEC1C2C);
      case RequestType.laundry:
        return Color(0xFF4195BF);
      case RequestType.delivery:
        return Color(0xFFF59E0B);
      default:
        return Color(0xFF666666);
    }
  }

  Color _getStatusBackgroundColor() {
    switch (request.status) {
      case RequestStatus.pending:
        return Color(0xFFFFF5E6);
      case RequestStatus.completed:
        return Color(0xFFE6F9F2);
      case RequestStatus.cancelled:
        return Color(0xFFFFE6E6);
    }
  }

  Color _getStatusTextColor() {
    switch (request.status) {
      case RequestStatus.pending:
        return Color(0xFFFF9500);
      case RequestStatus.completed:
        return Color(0xFF00B087);
      case RequestStatus.cancelled:
        return Color(0xFFEC1C2C);
    }
  }

  Color _getStatusBordorColor() {
    switch (request.status) {
      case RequestStatus.pending:
        return Color(0xFFD1924F40);
      case RequestStatus.completed:
        return Color(0xFF16A34A);
        return Color(0xffd1924f40).withOpacity(0.2);
      case RequestStatus.completed:
        return Color(0xFF16A34A).withOpacity(0.2);
      case RequestStatus.cancelled:
        return Color(0xFFEC1C2C);
    }
  }
}
