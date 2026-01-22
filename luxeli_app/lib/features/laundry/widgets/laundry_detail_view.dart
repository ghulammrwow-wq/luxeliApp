import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/requests/models/request_model.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class LaundryDetailView extends StatelessWidget {
  final RequestModel request;
  const LaundryDetailView({super.key, required this.request});

  static void show(BuildContext context, RequestModel request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LaundryDetailView(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    _buildRequestInfo(),
                    const SizedBox(height: 16),
                    _buildServiceDetails(context),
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
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Stack(
            children: [
              Center(
                child: const Text(
                  'Request details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Poppins",
                    color: Colors.black,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.close, size: 20, color: Colors.black54),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(
          height: 1,
          thickness: 0.5,
          color: Colors.black26,
        ),
      ],
    ),
  );
}

  Widget _buildRequestInfo() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              // Toggle expansion if needed
            },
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
                      color: Colors.black,
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_up,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                _InfoRow(label: 'Service', value: 'Laundry'),
                const SizedBox(height: 12),
                _InfoRow(label: 'ID', value: request.id.length > 5 ? request.id.substring(0, 5) : request.id),
                const SizedBox(height: 12),
                _InfoRow(
                  label: 'Request Date',
                  value: DateFormat('dd/MM/yyyy hh:mm a').format(request.date),
                ),
                const SizedBox(height: 12),
                const _StatusHeader(),
                const SizedBox(height: 8),
                _StatusItem(
                  time: DateFormat('dd/MM/yyyy hh:mm a').format(request.date),
                  status: request.statusText,
                  isPending: request.status == RequestStatus.pending,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDetails(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  // Toggle expansion if needed
                },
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
                          color: Colors.black,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_up,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(label: 'service', value: request.service ?? 'Standard wash'),
                    const SizedBox(height: 12),
                    if (request.itemCount != null) ...[
                      _InfoRow(label: 'Number of Units', value: 'x${request.itemCount}'),
                      const SizedBox(height: 12),
                       _InfoRow(label: 'Pick up', value: 'Today'),
                    const SizedBox(height: 12),
                     _InfoRow(label: 'Priority', value: 'Urgent'),
                    const SizedBox(height: 12),
                      
                      
                    ],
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
                    _NotesBox(notes: 'Laundry service request'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Cancel Button
        CustomButton(
          text: 'Cancel Request',
          onPressed: () {
            Navigator.pop(context);
          },
          backgroundColor: Color(0xFFFF0D0D),
          textColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          borderRadius: 8,
        ),
      ],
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

class _ServiceSummaryCard extends StatelessWidget {
  final RequestModel request;
  const _ServiceSummaryCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.local_laundry_service_outlined,
              size: 26,
              color: Colors.blue.shade600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.service ?? 'Standard wash',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Colors.black,
                  ),
                ),
                if (request.itemCount != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${request.itemCount} items',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      fontFamily: "Fustat",
                      color: Colors.black54,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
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
            fontSize: 13,
            fontFamily: "Poppins",
            color: Colors.black54,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontFamily: "Poppins",
              color: Colors.black,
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
            fontSize: 13,
            fontFamily: "Poppins",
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF000000).withOpacity(0.00),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              time,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: "Poppins",
                color: Colors.black54,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isPending
                  ? const Color(0xFFFFF4E6)
                  : const Color(0xFF5647E0).withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                fontFamily: "Poppins",
                color: isPending
                    ? const Color(0xFFFF9800)
                    : const Color(0xFF5647E0),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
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
          fontSize: 12,
          fontFamily: "Poppins",
          fontWeight: FontWeight.w400,
          color: Colors.black,
          height: 1.5,
        ),
      ),
    );
  }
}
