import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/cleaning_request_provider.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_shared_widgets.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';

class ScheduleSection extends StatelessWidget {
  const ScheduleSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CleaningRequestProvider>();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          const Text(
            'Choose your preferred cleaning time for one day or set it for multiple days.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(provider.schedules.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ScheduleItem(index: index),
            );
          }),
        ],
      ),
    );
  }
}

class ScheduleItem extends StatelessWidget {
  final int index;
  const ScheduleItem({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CleaningRequestProvider>(context);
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
  }
}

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

  Future<void> _selectTime(
    BuildContext context,
    CleaningRequestProvider provider,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      final hour = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final minute = picked.minute.toString().padLeft(2, '0');
      final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      final formattedTime =
          '${hour.toString().padLeft(2, '0')}:$minute $period';

      final schedule = provider.schedules[index];
      provider.updateSchedule(
        index,
        schedule.cleaningType ?? 'Full Room',
        formattedTime,
      );
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    CleaningRequestProvider provider,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      final formattedDate =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      final schedule = provider.schedules[index];
      provider.updateSchedule(
        index,
        schedule.cleaningType ?? 'Full Room',
        schedule.time ?? '09:00 AM',
        date: formattedDate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CleaningRequestProvider>(context);
    final schedule = provider.schedules[index];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => _selectDate(context, provider),
              child: Text(
                schedule.date,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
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
        _buildDetailRow('Cleaning Type', schedule.cleaningType ?? ''),
        const SizedBox(height: 10),
        _buildDetailRow(
          'Time',
          schedule.time ?? '',
          onTap: () => _selectTime(context, provider),
          icon: const CustomSvgIcon(
            assetPath: AppSvgIcons.blackClock,
            height: 16,
            width: 16,
          ),
        ),
        if (provider.specialInstructions.isNotEmpty) ...[
          const SizedBox(height: 12),
          DottedBorder(
            color: const Color(0xFFCCCCCC),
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
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    VoidCallback? onTap,
    Widget? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[icon, const SizedBox(width: 8)],
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
}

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
