import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/request_model.dart';
import '../providers/request_provider.dart';
import '../providers/request_ui_provider.dart';

class RequestFilterForm extends StatelessWidget {
  const RequestFilterForm({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<RequestUIProvider>(context);
    final requestProvider = Provider.of<RequestProvider>(
      context,
      listen: false,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropdown(
          label: 'Service',
          value: uiProvider.selectedService != null
              ? _getServiceTypeText(uiProvider.selectedService!)
              : null,
          hint: 'Select',
          onTap: () => _showServicePicker(context, uiProvider),
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: 'Status',
          value: uiProvider.selectedStatus != null
              ? _getStatusText(uiProvider.selectedStatus!)
              : null,
          hint: 'Select',
          onTap: () => _showStatusPicker(context, uiProvider),
        ),
        const SizedBox(height: 16),
        _buildDatePicker(
          context: context,
          label: 'Date',
          value: uiProvider.selectedDate != null
              ? DateFormat('dd/MM/yyyy').format(uiProvider.selectedDate!)
              : null,
          hint: 'Select date',
          onTap: () => _selectDate(context, uiProvider),
        ),
        const SizedBox(height: 24),
        _buildApplyButton(context, uiProvider, requestProvider),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    String? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Fustat',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value ?? hint,
                  style: TextStyle(
                    fontFamily: 'Fustat',
                    fontSize: 14,
                    color: value != null
                        ? Colors.black
                        : Colors.black.withOpacity(0.4),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 20,
                  color: Colors.black.withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker({
    required BuildContext context,
    required String label,
    String? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Fustat',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value ?? hint,
                  style: TextStyle(
                    fontFamily: 'Fustat',
                    fontSize: 14,
                    color: value != null
                        ? Colors.black
                        : Colors.black.withOpacity(0.4),
                  ),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Colors.black.withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildApplyButton(
    BuildContext context,
    RequestUIProvider uiProvider,
    RequestProvider requestProvider,
  ) {
    return GestureDetector(
      onTap: () {
        final filter = RequestFilter(
          serviceType: uiProvider.selectedService,
          status: uiProvider.selectedStatus,
          date: uiProvider.selectedDate,
        );
        requestProvider.applyFilter(filter);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF01286B),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            'Apply',
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  void _showServicePicker(BuildContext context, RequestUIProvider uiProvider) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PickerList(
        items: RequestType.values
            .map(
              (type) => _PickerItem(
                label: _getServiceTypeText(type),
                onSelected: () => uiProvider.setService(type),
              ),
            )
            .toList(),
      ),
    );
  }

  void _showStatusPicker(BuildContext context, RequestUIProvider uiProvider) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _PickerList(
        items: RequestStatus.values
            .map(
              (status) => _PickerItem(
                label: _getStatusText(status),
                onSelected: () => uiProvider.setStatus(status),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    RequestUIProvider uiProvider,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: uiProvider.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) uiProvider.setDate(picked);
  }

  String _getServiceTypeText(RequestType type) {
    switch (type) {
      case RequestType.housekeeping:
        return 'Housekeeping';
      case RequestType.laundry:
        return 'Laundry';
      case RequestType.delivery:
        return 'Delivery';
      case RequestType.roomService:
        return 'Room Service';
      case RequestType.maintenance:
        return 'Maintenance';
    }
  }

  String _getStatusText(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.completed:
        return 'Completed';
      case RequestStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class _PickerList extends StatelessWidget {
  final List<_PickerItem> items;
  const _PickerList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: items),
    );
  }
}

class _PickerItem extends StatelessWidget {
  final String label;
  final VoidCallback onSelected;
  const _PickerItem({required this.label, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      onTap: () {
        onSelected();
        Navigator.pop(context);
      },
    );
  }
}
