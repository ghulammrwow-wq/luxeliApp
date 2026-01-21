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
  final List<CleaningSchedule> _schedules = [
    CleaningSchedule(
      date: '15/09/2025',
      cleaningType: 'Full Room',
      time: '03:00 PM - 03:30 PM',
      isExpanded: true,
    ),
    CleaningSchedule(date: '15/09/2025'),
    CleaningSchedule(date: '15/09/2025'),
    CleaningSchedule(date: '15/09/2025'),
    CleaningSchedule(date: '15/09/2025'),
  ];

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

  void updateSchedule(int index, String cleaningType, String time) {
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

      DateTime _parseTimeHelper(String timeStr) {
        final now = DateTime.now();
        try {
          final parts = timeStr.trim().split(' ');
          final timeParts = parts[0].split(':');
          int hour = int.parse(timeParts[0]);
          final minute = int.parse(timeParts[1]);
          final isPM = parts[1].toUpperCase() == 'PM';

          if (isPM && hour < 12) hour += 12;
          if (!isPM && hour == 12) hour = 0;

          return DateTime(now.year, now.month, now.day, hour, minute);
        } catch (e) {
          return now;
        }
      }

      // Extract schedule info and set requestTime from first schedule
      String schedulesInfo = _schedules
          .where((s) => s.cleaningType != null && s.time != null)
          .map((s) => "${s.cleaningType} at ${s.time}")
          .join(", ");

      final notes = 'Cleaning: $schedulesInfo. Note: $_specialInstructions';

      DateTime requestTime = DateTime.now();
      if (_schedules.isNotEmpty && _schedules[0].time != null) {
        final firstTime = _schedules[0].time!.split(' - ')[0];
        requestTime = _parseTimeHelper(firstTime);
      }

      final newRequest = HousekeepingRequest(
        id: requestId,
        serviceType: 'Custom Cleaning',
        requestTime: requestTime,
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
