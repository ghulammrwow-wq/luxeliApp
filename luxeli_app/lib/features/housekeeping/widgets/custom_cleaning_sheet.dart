import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';

// ==================== PROVIDER ====================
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

      // Extract schedule info
      final notes =
          'Instructions: $_specialInstructions. Schedules: ${_schedules.map((s) => "${s.date}: ${s.cleaningType} (${s.time})").join(", ")}';

      final newRequest = HousekeepingRequest(
        id: requestId,
        serviceType: 'Custom Cleaning',
        requestTime: DateTime.now(),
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

// ==================== DOTTED BORDER ====================
class DottedBorder extends StatelessWidget {
  final Widget child;
  final Color color;
  final double strokeWidth;
  final double gap;
  final double radius;

  const DottedBorder({
    super.key,
    required this.child,
    this.color = const Color(0xFFE0E0E0),
    this.strokeWidth = 1.0,
    this.gap = 4.0,
    this.radius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DottedBorderPainter(
        color: color,
        strokeWidth: strokeWidth,
        gap: gap,
        radius: radius,
      ),
      child: child,
    );
  }
}

class DottedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double radius;

  DottedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.gap,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );

    _drawDottedPath(canvas, path, paint);
  }

  void _drawDottedPath(Canvas canvas, Path path, Paint paint) {
    final dashWidth = gap;
    final dashSpace = gap;
    double distance = 0.0;

    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        final nextDistance = distance + dashWidth;
        final extractPath = pathMetric.extractPath(
          distance,
          nextDistance > pathMetric.length ? pathMetric.length : nextDistance,
        );
        canvas.drawPath(extractPath, paint);
        distance = nextDistance + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(DottedBorderPainter oldDelegate) => false;
}

// ==================== BOTTOM SHEET ====================
class RequestCleaningBottomSheet extends StatelessWidget {
  const RequestCleaningBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider(
        create: (_) => CleaningRequestProvider(),
        child: const RequestCleaningBottomSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height:
          MediaQuery.of(context).size.height * 0.85, // Giving it some height
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Request cleaning',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close,
                    size: 22,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    const Text(
                      'Tell us when you\'d like your room to be cleaned and any special instructions.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF666666),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Schedule Section
                    const ScheduleSection(),

                    const SizedBox(height: 20),

                    // Send Request Button
                    Consumer<CleaningRequestProvider>(
                      builder: (context, provider, _) {
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              provider.sendRequest(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF001F3F),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Send request',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== SCHEDULE SECTION ====================
class ScheduleSection extends StatelessWidget {
  const ScheduleSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CleaningRequestProvider>(
      builder: (context, provider, _) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Schedule section',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_up,
                    size: 20,
                    color: Color(0xFF666666),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              const Text(
                'Choose your preferred cleaning time for one day or set it for multiple days.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),

              // Schedule Items
              ...List.generate(provider.schedules.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ScheduleItem(index: index),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ==================== SCHEDULE ITEM ====================
class ScheduleItem extends StatelessWidget {
  final int index;

  const ScheduleItem({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return Consumer<CleaningRequestProvider>(
      builder: (context, provider, _) {
        final schedule = provider.schedules[index];

        return GestureDetector(
          onTap: () {
            if (!schedule.isExpanded) {
              provider.toggleScheduleExpansion(index);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(14),
            child: schedule.isExpanded
                ? ExpandedScheduleItem(index: index)
                : CollapsedScheduleItem(schedule: schedule),
          ),
        );
      },
    );
  }
}

// ==================== EXPANDED SCHEDULE ITEM ====================
class ExpandedScheduleItem extends StatelessWidget {
  final int index;

  const ExpandedScheduleItem({super.key, required this.index});

  void _showNoteDialog(BuildContext context, CleaningRequestProvider provider) {
    final controller = TextEditingController(
      text: provider.specialInstructions,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Special Instructions',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Enter your note here...',
            hintStyle: TextStyle(fontSize: 13, color: Color(0xFF999999)),
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.all(12),
          ),
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.updateSpecialInstructions(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CleaningRequestProvider>(
      builder: (context, provider, _) {
        final schedule = provider.schedules[index];

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  schedule.date,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                GestureDetector(
                  onTap: () => _showNoteDialog(context, provider),
                  child: SvgPicture.string(
                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
                      <path d="M14.166 2.5009C14.3849 2.28203 14.6447 2.10842 14.9307 1.98996C15.2167 1.87151 15.5232 1.81055 15.8327 1.81055C16.1422 1.81055 16.4487 1.87151 16.7347 1.98996C17.0206 2.10842 17.2805 2.28203 17.4993 2.5009C17.7182 2.71977 17.8918 2.97961 18.0103 3.26558C18.1287 3.55154 18.1897 3.85804 18.1897 4.16757C18.1897 4.4771 18.1287 4.78359 18.0103 5.06956C17.8918 5.35553 17.7182 5.61537 17.4993 5.83424L6.24935 17.0842L1.66602 18.3342L2.91602 13.7509L14.166 2.5009Z" stroke="#1A1A1A" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                    </svg>''',
                    width: 20,
                    height: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Cleaning Type',
                  style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
                ),
                Text(
                  schedule.cleaningType ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Time',
                  style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
                ),
                Text(
                  schedule.time ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            if (provider.specialInstructions.isNotEmpty) ...[
              const SizedBox(height: 12),
              DottedBorder(
                color: const Color(0xFFCCCCCC),
                strokeWidth: 1,
                gap: 4,
                radius: 6,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    provider.specialInstructions,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF666666),
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ==================== COLLAPSED SCHEDULE ITEM ====================
class CollapsedScheduleItem extends StatelessWidget {
  final CleaningSchedule schedule;

  const CollapsedScheduleItem({super.key, required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          schedule.date,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A1A),
          ),
        ),
        SvgPicture.string(
          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M10 5V15M5 10H15" stroke="#1A1A1A" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
          </svg>''',
          width: 20,
          height: 20,
        ),
      ],
    );
  }
}
