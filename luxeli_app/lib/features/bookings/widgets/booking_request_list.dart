import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_request_card.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_detail_view.dart';

class BookingRequestList extends StatelessWidget {
  final List<Booking> bookings;
  const BookingRequestList({super.key, required this.bookings});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const SizedBox.shrink();
    }

    final Map<String, List<Booking>> groupedBookings = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    for (var booking in bookings) {
      final bookingDate = DateTime(
        booking.bookingDate.year,
        booking.bookingDate.month,
        booking.bookingDate.day,
      );
      String dateKey;
      if (bookingDate.isAtSameMomentAs(today)) {
        dateKey = 'Today';
      } else if (bookingDate.isAtSameMomentAs(yesterday)) {
        dateKey = 'Yesterday';
      } else {
        dateKey = DateFormat('dd/MM/yyyy').format(booking.bookingDate);
      }
      groupedBookings.putIfAbsent(dateKey, () => []).add(booking);
    }

    final sortedKeys = groupedBookings.keys.toList();
    sortedKeys.sort((a, b) {
      if (a == 'Today') return -1;
      if (b == 'Today') return 1;
      if (a == 'Yesterday') return -1;
      if (b == 'Yesterday') return 1;
      try {
        final dateA = DateFormat('dd/MM/yyyy').parse(a);
        final dateB = DateFormat('dd/MM/yyyy').parse(b);
        return dateB.compareTo(dateA);
      } catch (e) {
        return 0;
      }
    });

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final dateKey = sortedKeys[index];
        final bookingsForDate = groupedBookings[dateKey]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                dateKey,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Fustat",
                  color: Color(0xFF333333),
                ),
              ),
            ),
            ...bookingsForDate.map(
              (booking) => BookingRequestCard(
                booking: booking,
                onViewDetails: () {
                  BookingDetailView.show(context, booking);
                },
                onCancel: () {
                  // TODO: Implement cancel logic
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
