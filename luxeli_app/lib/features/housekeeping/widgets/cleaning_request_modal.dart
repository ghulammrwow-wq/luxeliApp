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
import 'dart:math';

class CleaningRequestModal extends StatelessWidget {
  const CleaningRequestModal({super.key});

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<HousekeepingUIProvider>(context);

    final List<String> availableTimes = [
      '07:00 AM',
      '08:00 AM',
      '09:00 AM',
      '10:00 AM',
      '11:00 AM',
      '12:00 PM',
      '01:00 PM',
      '02:00 PM',
      '03:00 PM',
      '04:00 PM',
      '05:00 PM',
      '06:00 PM',
    ];

    void submitCleaningRequest() {
      try {
        if (uiProvider.selectedCleaningType == 'Custom') {
          Navigator.of(context).pop();
          CustomFlushbar.showInfo(
            context,
            title: 'Info',
            message: 'Navigating to Custom Cleaning Screen...',
          );
          return;
        }

        final random = Random();
        final String requestId = (random.nextInt(90000) + 10000).toString();
        final qrProvider = Provider.of<QRScannerProvider>(
          context,
          listen: false,
        );

        final newRequest = HousekeepingRequest(
          id: requestId,
          serviceType: uiProvider.selectedCleaningType,
          requestTime: DateTime.now(),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            const Text(
              'Cleaning type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 12),
            _buildTypeSelection(context, uiProvider),
            const SizedBox(height: 16),
            if (uiProvider.selectedCleaningType == 'Full room')
              _buildTimeSelection(uiProvider, availableTimes),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: submitCleaningRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A3B78),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Confirm',
                  style: TextStyle(
                    fontSize: 18,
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

  Widget _buildHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '15/09/2025',
          style: TextStyle(
            fontSize: 18,
            fontFamily: "Fustat",
            fontWeight: FontWeight.w700,
            color: Color(0xFF333333),
          ),
        ),
        Icon(Icons.close, color: Color(0xFF757575)),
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
    HousekeepingUIProvider uiProvider,
    List<String> times,
  ) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.access_time, color: Color(0xFF757575)),
            const SizedBox(width: 8),
            _buildTimeDisplay(uiProvider.selectedTime),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward, color: Color(0xFF757575)),
            const SizedBox(width: 12),
            _buildTimeDisplay('09:30 AM'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: ListView.builder(
            itemCount: times.length,
            itemBuilder: (context, index) {
              final time = times[index];
              final isSelected = time == uiProvider.selectedTime;
              return GestureDetector(
                onTap: () => uiProvider.setSelectedTime(time),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFE3F2FD)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    time,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xFF0A3B78)
                          : const Color(0xFF333333),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeDisplay(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(
        time,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF333333),
        ),
      ),
    );
  }
}
