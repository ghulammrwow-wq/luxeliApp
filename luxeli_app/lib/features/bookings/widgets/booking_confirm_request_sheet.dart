import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader and BookingStepIndicator
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class BookingConfirmRequestSheet extends StatelessWidget {
  const BookingConfirmRequestSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const BookingConfirmRequestSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BookingProvider>(context);
    final booking = provider.selectedBookingTemplate;

    if (booking == null) return const SizedBox.shrink();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.95,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request service"),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Confirm your request details",
                    subtitle:
                        "Check your service details and complete your request.",
                    step: 2,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),
                  _buildServiceSummaryCard(booking),
                  const SizedBox(height: 32),
                  const Text(
                    "Schedule section",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDatePicker(context, provider),
                  const SizedBox(height: 16),
                  _buildTimePicker(context, provider),
                  const SizedBox(height: 32),
                  const Text(
                    "Additional notes",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: "Note",
                    hintText: "Enter any additional notes...",
                    maxLines: 4,
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    onPressed: () =>
                        _handleSendRequest(context, provider, booking),
                    label: "Send request",
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSummaryCard(Booking booking) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              booking.serviceImage,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 64,
                height: 64,
                color: Colors.grey.shade100,
                child: const Icon(
                  Icons.broken_image,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.serviceName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Rorem ipsum dolor sit amet, consectetur adipiscing elit...",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9EA3A8),
                    fontFamily: "Fustat",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "${booking.price.toStringAsFixed(0)}\$",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              fontFamily: "Fustat",
              color: Color(0xFF55C8F5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, BookingProvider provider) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime(2030),
          initialDate: provider.selectedDate ?? DateTime.now(),
        );
        if (date != null) provider.setDate(date);
      },
      child: AbsorbPointer(
        child: CustomTextField(
          label: "Date",
          hintText: "Select Date",
          suffixIcon: const Icon(
            Icons.calendar_month_outlined,
            color: Color(0xFF333333),
          ),
          controller: TextEditingController(
            text: provider.selectedDate == null
                ? ""
                : "${provider.selectedDate!.day.toString().padLeft(2, '0')}/${provider.selectedDate!.month.toString().padLeft(2, '0')}/${provider.selectedDate!.year}",
          ),
          onChanged: (_) {},
        ),
      ),
    );
  }

  Widget _buildTimePicker(BuildContext context, BookingProvider provider) {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: provider.selectedTime ?? TimeOfDay.now(),
        );
        if (time != null) provider.setTime(time);
      },
      child: AbsorbPointer(
        child: CustomTextField(
          label: "Time",
          hintText: "Select Time",
          suffixIcon: const Icon(Icons.access_time, color: Color(0xFF333333)),
          controller: TextEditingController(
            text: provider.selectedTime == null
                ? ""
                : provider.selectedTime!.format(context),
          ),
          onChanged: (_) {},
        ),
      ),
    );
  }

  Future<void> _handleSendRequest(
    BuildContext context,
    BookingProvider provider,
    Booking booking,
  ) async {
    if (provider.selectedDate != null && provider.selectedTime != null) {
      final newBooking = Booking(
        id: "BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}",
        serviceId: booking.serviceId,
        serviceName: booking.serviceName,
        serviceImage: booking.serviceImage,
        serviceDescription: booking.serviceDescription,
        price: booking.price,
        bookingDate: provider.selectedDate!,
        timeSlot: provider.selectedTime!.format(context),
        customerNotes: "",
        status: "new",
        category: booking.category,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        location: booking.location,
      );
      await provider.addBooking(newBooking);
      if (!context.mounted) return;
      Navigator.pop(context);
    }
  }
}
