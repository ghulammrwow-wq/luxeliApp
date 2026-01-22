import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';

class CleaningSchedule {
  String date;
  String? cleaningType;
  String? time;
  bool isExpanded;

  CleaningSchedule({
    required this.date,
    this.cleaningType,
    this.time,
    this.isExpanded = false,
  });
}

class CleaningRequestProvider extends ChangeNotifier {
  static String _getCurrentDateStr() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
  }

  final List<CleaningSchedule> _schedules = List.generate(
    5,
    (index) => CleaningSchedule(
      date: _getCurrentDateStr(),
      cleaningType: index == 0 ? 'Full Room' : null,
      time: index == 0 ? '03:00 PM - 03:30 PM' : null,
      isExpanded: index == 0,
    ),
  );

  String _specialInstructions = '';

  List<CleaningSchedule> get schedules => _schedules;
  String get specialInstructions => _specialInstructions;

  void updateSpecialInstructions(String value) {
    _specialInstructions = value;
    notifyListeners();
  }

  void toggleScheduleExpansion(int index) {
    _schedules[index].isExpanded = !_schedules[index].isExpanded;
    notifyListeners();
  }

  void updateSchedule(
    int index,
    String cleaningType,
    String time, {
    String? date,
  }) {
    if (date != null) _schedules[index].date = date;
    _schedules[index].cleaningType = cleaningType;
    _schedules[index].time = time;
    notifyListeners();
  }

  void sendRequest(BuildContext context) {
    try {
      final random = Random();
      final String requestId = (random.nextInt(90000) + 10000).toString();

      final qrProvider = Provider.of<QRScannerProvider>(context, listen: false);

      final roomId = qrProvider.scannedRoom?.roomId;
      final partnerId = qrProvider.scannedRoom?.partnerId;
      final roomName = qrProvider.scannedRoom?.roomName;
      final guestName = qrProvider.assignedGuest?.guestName;
      final guestPhone = qrProvider.assignedGuest?.guestPhone;

      DateTime _parseTimeHelper(String timeStr, String dateStr) {
        final now = DateTime.now();
        try {
          // Parse date
          final dateParts = dateStr.split('/');
          final day = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          final year = int.parse(dateParts[2]);

          final parts = timeStr.trim().split(' ');
          final timeParts = parts[0].split(':');
          int hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          final isPM = parts[1].toUpperCase() == 'PM';

          if (isPM && hour < 12) hour += 12;
          if (!isPM && hour == 12) hour = 0;

          return DateTime(year, month, day, hour, minute);
        } catch (e) {
          return now;
        }
      }

      // Extract schedule info
      String schedulesInfo = _schedules
          .where((s) => s.cleaningType != null && s.time != null)
          .map((s) => "${s.cleaningType} at ${s.time}")
          .join(", ");

      String firstTimeStr = "Custom";
      DateTime requestTime = DateTime.now();
      if (_schedules.isNotEmpty && _schedules[0].time != null) {
        firstTimeStr = _schedules[0].time!.split(' - ')[0];
        requestTime = _parseTimeHelper(firstTimeStr, _schedules[0].date);
      }

      final notes = 'Cleaning: $schedulesInfo. Note: $_specialInstructions';

      final newRequest = HousekeepingRequest(
        id: requestId,
        serviceType: 'Custom Cleaning',
        cleaningType: 'custom', // Valid enum for backend
        requestTime: requestTime, // Use the selected time
        notes: notes,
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
              Navigator.pop(context); // Close the sheet

              CustomFlushbar.showSuccess(
                context,
                title: 'Success',
                message: 'Request sent successfully',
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
        message: 'Failed to send request: $e',
      );
    }
  }
}
