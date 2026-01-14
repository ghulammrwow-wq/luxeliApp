import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_detail_card.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_confirm_request_sheet.dart'; // We will create this next
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class BookingServiceDetailDialog extends StatelessWidget {
  const BookingServiceDetailDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const BookingServiceDetailDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BookingProvider>(context);
    final booking = provider.selectedBookingTemplate;

    if (booking == null) return const SizedBox.shrink();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingBottomSheetHeader(
              title: "Service details",
              showProgress: false,
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 20),
            BookingServiceDetailCard(booking: booking),
            const SizedBox(height: 24),
            CustomButton(
              onPressed: () {
                provider.nextStep();
                Navigator.pop(context); // Close dialog
                BookingConfirmRequestSheet.show(context);
              },
              label: "Book now",
            ),
          ],
        ),
      ),
    );
  }
}
