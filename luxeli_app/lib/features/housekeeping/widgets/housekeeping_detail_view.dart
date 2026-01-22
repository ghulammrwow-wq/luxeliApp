import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class HousekeepingDetailView extends StatelessWidget {
  final HousekeepingRequest request;
  const HousekeepingDetailView({super.key, required this.request});

  static void show(BuildContext context, HousekeepingRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => HousekeepingDetailView(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HousekeepingProvider>(context);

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
                    _buildServiceDetails(context, provider),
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

  Widget _buildRequestInfo(HousekeepingProvider provider) {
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
                      color: Colors.black,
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
                  _InfoRow(label: 'Service', value: 'Housekeeping'),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'ID', value: request.id.length > 5 ? request.id.substring(0, 5) : request.id),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Request Date',
                    value: DateFormat(
                      'dd/MM/yyyy hh:mm a',
                    ).format(request.requestTime),
                  ),
                  const SizedBox(height: 12),
                   _InfoRow(label: 'Request type', value: 'Items needed'),
                  const SizedBox(height: 12),
                  const _StatusHeader(),
                  const SizedBox(height: 8),
                  _StatusItem(
                    time: DateFormat(
                      'dd/MM/yyyy hh:mm a',
                    ).format(request.requestTime),
                    status: request.status,
                    isPending: request.status.toLowerCase() == 'pending' || request.status.toLowerCase() == 'new',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServiceDetails(BuildContext context, HousekeepingProvider provider) {
    return Column(
      children: [
        // Container 1: Items
        Container(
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
                        'Items',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: "Fustat",
                          color: Colors.black,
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
                      _ServiceSummaryCard(request: request),
                      const SizedBox(height: 16),
                      if (request.items != null && request.items!.isNotEmpty) ...[
                        const Text(
                          'Items',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: "Fustat",
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _ItemsBox(items: request.items!),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (provider.isServiceDetailsExpanded) ...[
          const SizedBox(height: 16),
          // Container 2: Service details
          Container(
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
                            color: Colors.black,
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(label: 'Service Type', value: request.serviceType),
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
                      _NotesBox(notes: request.notes ?? ''),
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
  final HousekeepingRequest request;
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
              Icons.cleaning_services,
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
                  request.serviceType,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Colors.black,
                  ),
                ),
               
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

class _ItemsBox extends StatelessWidget {
  final Map<String, dynamic> items;
  const _ItemsBox({required this.items});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'x${entry.value}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
