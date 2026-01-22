import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_ui_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/cleaning_type_card.dart';
import 'package:luxeli_app/features/housekeeping/widgets/custom_cleaning_sheet.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'dart:math';

class CleaningRequestModal extends StatelessWidget {
  const CleaningRequestModal({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<HousekeepingUIProvider>(context);

    Future<void> _selectTime(BuildContext context, bool isStart) async {
      final TimeOfDay? picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (picked != null) {
        final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
        final minute = picked.minute.toString().padLeft(2, '0');
        final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
        final formatted = '${hour.toString().padLeft(2, '0')}:$minute $period';
        if (isStart) {
          uiProvider.setStartTime(formatted);
        } else {
          uiProvider.setEndTime(formatted);
        }
      }
    }

    DateTime _parseSelectedTime(String timeStr, DateTime selectedDate) {
      try {
        final parts = timeStr.trim().split(' ');
        final timeParts = parts[0].split(':');
        int hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        final isPM = parts[1].toUpperCase() == 'PM';

        if (isPM && hour < 12) hour += 12;
        if (!isPM && hour == 12) hour = 0;

        return DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          hour,
          minute,
        );
      } catch (e) {
        return selectedDate;
      }
    }

    Future<void> selectDate(BuildContext context) async {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: uiProvider.selectedDate,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );
      if (picked != null) {
        uiProvider.setSelectedDate(picked);
      }
    }

    void submitCleaningRequest() {
      try {
        if (uiProvider.selectedCleaningType == 'Custom') {
          Navigator.of(context).pop();
          RequestCleaningBottomSheet.show(context);
          return;
        }

        final random = Random();
        final String requestId = (random.nextInt(90000) + 10000).toString();
        final qrProvider = Provider.of<QRScannerProvider>(
          context,
          listen: false,
        );

        // Use selected date and START time for requestTime
        final selectedDateTime = _parseSelectedTime(
          uiProvider.startTime,
          uiProvider.selectedDate,
        );

        final newRequest = HousekeepingRequest(
          id: requestId,
          serviceType: uiProvider.selectedCleaningType,
          cleaningType: uiProvider.selectedCleaningType == 'Full room'
              ? 'full room'
              : 'quick refresh',
          requestTime: selectedDateTime,
          notes: 'Requested for ${uiProvider.selectedTime}',
          roomId: qrProvider.scannedRoom?.roomId,
          partnerId: qrProvider.scannedRoom?.partnerId,
          roomName: qrProvider.scannedRoom?.roomName,
          guestName: qrProvider.assignedGuest?.guestName,
          guestPhone: qrProvider.assignedGuest?.guestPhone,
        );

        Provider.of<HousekeepingProvider>(context, listen: false)
            .addRequest(newRequest)
            .then((_) {
              if (context.mounted) {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.housekeeping);
                CustomFlushbar.showSuccess(
                  context,
                  title: 'Success',
                  message: 'Confirmation successfully sent!',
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
                  message: provider.error ?? e.toString(),
                );
              }
            });
      } catch (e) {
        CustomFlushbar.showError(
          context,
          title: 'Error',
          message: 'Failed to prepare request: $e',
        );
      }
    }

    return Dialog(
      alignment: Alignment.center,
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, uiProvider, selectDate),
            const SizedBox(height: 12),
            const Text(
              'Cleaning type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: "Fustat",
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 12),
            _buildTypeSelection(context, uiProvider),
            const SizedBox(height: 16),
            if (uiProvider.selectedCleaningType == 'Full room' ||
                uiProvider.selectedCleaningType == 'Quick refresh')
              _buildTimeSelection(context, uiProvider, _selectTime),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Confirm',
              onPressed: submitCleaningRequest,
              isLoading: Provider.of<HousekeepingProvider>(context).isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    HousekeepingUIProvider uiProvider,
    Function(BuildContext) onSelectDate,
  ) {
    final date = uiProvider.selectedDate;
    final formattedDate =
        "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => onSelectDate(context),
          child: Row(
            children: [
              Text(
                formattedDate,
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: "Fustat",
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.calendar_today,
                size: 18,
                color: Color(0xFF333333),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7F8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, size: 20, color: Color(0xFF8A9096)),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelection(
    BuildContext context,
    HousekeepingUIProvider uiProvider,
  ) {
    return Row(
      children: [
        Expanded(
          child: CleaningTypeCard(
            assetPath: AppSvgIcons.bad,
            title: 'Full room',
            isSelected: uiProvider.selectedCleaningType == 'Full room',
            onTap: () => uiProvider.setSelectedCleaningType('Full room'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: CleaningTypeCard(
            assetPath: AppSvgIcons.quickRefresh,
            title: 'Quick refresh',
            isSelected: uiProvider.selectedCleaningType == 'Quick refresh',
            onTap: () => uiProvider.setSelectedCleaningType('Quick refresh'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: CleaningTypeCard(
            assetPath: AppSvgIcons.filterVertical,
            title: 'Custom',
            isSelected: uiProvider.selectedCleaningType == 'Custom',
            onTap: () {
              Navigator.pop(context);
              RequestCleaningBottomSheet.show(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelection(
    BuildContext context,
    HousekeepingUIProvider uiProvider,
    Function(BuildContext, bool) onSelectTime,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Time',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: "Fustat",
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Select start and end time for the service.',
          style: TextStyle(
            fontSize: 12,
            fontFamily: "Fustat",
            color: Color(0xFF8A9096),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Start time',
                    style: TextStyle(fontSize: 12, color: Color(0xFF8A9096)),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => onSelectTime(context, true),
                    child: _buildSelectionDisplay(
                      uiProvider.startTime,
                      assetPath: AppSvgIcons.blackClock,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'End time',
                    style: TextStyle(fontSize: 12, color: Color(0xFF8A9096)),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => onSelectTime(context, false),
                    child: _buildSelectionDisplay(
                      uiProvider.endTime,
                      assetPath: AppSvgIcons.blackClock,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectionDisplay(
    String text, {
    IconData? iconData,
    String? assetPath,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null)
            Icon(iconData, size: 18, color: const Color(0xFF333333))
          else if (assetPath != null)
            CustomSvgIcon(assetPath: assetPath, height: 18, width: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: "Fustat",
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
