import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/request_model.dart';
import '../providers/request_provider.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;

  const RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.fromARGB(255, 212, 218, 221), Color(0xFF56C6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        margin: EdgeInsets.all(1), // Inner margin to show the gradient border
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10), // Slightly smaller radius
          border: Border.all(color: Color(0xFFE8E8E8), width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getIconBackgroundColor(),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_getIcon(), size: 20, color: _getIconColor()),
                  ),

                  SizedBox(width: 12),

                  // Title and ID
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.typeText,
                          style: TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'ID : ${request.id}',
                          style: TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status Badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusBackgroundColor(),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      request.statusText,
                      style: TextStyle(
                        fontFamily: 'Fustat',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _getStatusTextColor(),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Details Grid
              Row(
                children: [
                  // Date Column
                  _buildDateColumn(),

                  SizedBox(width: 40),

                  // Details Column
                  Expanded(child: _buildDetailsColumn()),
                ],
              ),

              SizedBox(height: 16),

              // Action Buttons
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: TextStyle(
            fontFamily: 'Fustat',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: Colors.black.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: 4),
        Text(
          DateFormat('dd/MM/yyyy HH:mm a').format(request.date),
          style: TextStyle(
            fontFamily: 'Fustat',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsColumn() {
    final details = _getRequestDetails();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: details.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                entry.key,
                style: TextStyle(
                  fontFamily: 'Fustat',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.black.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(width: 40),
              Text(
                entry.value,
                style: TextStyle(
                  fontFamily: 'Fustat',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Map<String, String> _getRequestDetails() {
    switch (request.type) {
      case RequestType.housekeeping:
        return {
          'Request type': request.requestTypeDetail ?? 'Standard cleaning',
        };
      case RequestType.laundry:
        return {
          'Service': request.service ?? 'Standard wash',
          'Items': 'x${request.itemCount ?? 0}',
        };
      case RequestType.delivery:
        return {
          'Pick up': request.pickupLocation ?? 'Room',
          'Items': 'x${request.itemCount ?? 0}',
        };
      default:
        return {};
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // View Details Button
        Expanded(
          child: GestureDetector(
            onTap: () {
              context.read<RequestProvider>().viewRequestDetails(request.id);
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
                    fontFamily: 'Fustat',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Cancel Button (only for pending requests)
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
                      fontFamily: 'Fustat',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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
}
