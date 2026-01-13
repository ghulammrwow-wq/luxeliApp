import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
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
    final ValueNotifier<String> selectedCleaningType = ValueNotifier(
      'Full room',
    );
    final ValueNotifier<String> selectedTime = ValueNotifier('09:00 AM');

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
        if (selectedCleaningType.value == 'Custom') {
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

        final roomId = qrProvider.scannedRoom?.roomId;
        final partnerId = qrProvider.scannedRoom?.partnerId;
        final roomName = qrProvider.scannedRoom?.roomName;
        final guestName = qrProvider.assignedGuest?.guestName;
        final guestPhone = qrProvider.assignedGuest?.guestPhone;

        final newRequest = HousekeepingRequest(
          id: requestId,
          serviceType: selectedCleaningType.value,
          requestTime: DateTime.now(),
          notes: 'Requested for ${selectedTime.value}',
          roomId: roomId,
          partnerId: partnerId,
          roomName: roomName,
          guestName: guestName,
          guestPhone: guestPhone,
        );

        Provider.of<HousekeepingProvider>(context, listen: false)
            .addRequest(newRequest)
            .then((_) {
              if (context.mounted) {
                Navigator.of(context).pop(); // Close the modal
                Navigator.of(context).pushNamed(AppRoutes.housekeeping);

                CustomFlushbar.showSuccess(
                  context,
                  title: 'Success',
                  message: 'Confirmation successfully sent!',
                  duration: const Duration(seconds: 2),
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
                  message:
                      provider.error ??
                      e.toString().replaceFirst('Exception: ', ''),
                );
              }
            });
      } catch (e) {
        debugPrint('Error preparing request: $e');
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
        child: ValueListenableBuilder<String>(
          valueListenable: selectedCleaningType,
          builder: (context, currentType, _) {
            final bool showTimePicker = currentType == 'Full room';

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '15/09/2025', // Static date for now
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: "Fustat",
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const Spacer(),

                    Icon(Icons.close, color: Color(0xFF757575)),
                  ],
                ),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CleaningTypeCard(
                        assetPath: AppSvgIcons.bad,
                        title: 'Full room',
                        isSelected: currentType == 'Full room',
                        onTap: () => selectedCleaningType.value = 'Full room',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: CleaningTypeCard(
                        assetPath: AppSvgIcons.quickRefresh,
                        title: 'Quick refresh',
                        isSelected: currentType == 'Quick refresh',
                        onTap: () =>
                            selectedCleaningType.value = 'Quick refresh',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: CleaningTypeCard(
                        assetPath: AppSvgIcons
                            .filterVertical, // Using filter/sliders for Custom
                        title: 'Custom',
                        isSelected: currentType == 'Custom',
                        onTap: () {
                          Navigator.pop(context); // Close current dialog
                          RequestCleaningBottomSheet.show(
                            context,
                          ); // Open Custom Sheet
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Wrap Time Picker in Visibility to maintain size for Custom/Quick Refresh if needed
                Visibility(
                  visible: showTimePicker, // Only visible for Full room
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: Color(0xFF757575),
                          ),
                          const SizedBox(width: 8),
                          ValueListenableBuilder<String>(
                            valueListenable: selectedTime,
                            builder: (context, currentTime, child) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE0E0E0),
                                  ),
                                ),
                                child: Text(
                                  currentTime,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF333333),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.arrow_forward,
                            color: Color(0xFF757575),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                              ),
                            ),
                            child: const Text(
                              '09:30 AM', // Static end time for now
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF333333),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Time selection list
                      ValueListenableBuilder<String>(
                        valueListenable: selectedTime,
                        builder: (context, currentTime, child) {
                          return Container(
                            height:
                                120, // Fixed height for the scrollable time list
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                              ),
                            ),
                            child: ListView.builder(
                              itemCount: availableTimes.length,
                              itemBuilder: (context, index) {
                                final time = availableTimes[index];
                                final isSelected = time == currentTime;
                                return GestureDetector(
                                  onTap: () => selectedTime.value = time,
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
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
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: submitCleaningRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A3B78),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                      minimumSize: const Size(
                        double.infinity,
                        50,
                      ), // Full width based on confirm btn appearance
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
            );
          },
        ),
      ),
    );
  }
}
