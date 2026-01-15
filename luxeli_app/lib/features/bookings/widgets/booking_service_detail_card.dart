import 'package:flutter/material.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';

class BookingServiceDetailCard extends StatelessWidget {
  final Booking booking;
  const BookingServiceDetailCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            booking.serviceImage,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 180,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 180,
              width: double.infinity,
              color: Colors.grey.shade100,
              child: const Icon(
                Icons.broken_image,
                color: Colors.grey,
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: Color(0xFF9EA3A8),
                ),
                const SizedBox(width: 4),
                const Text(
                  "Location",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
              ],
            ),
            const Text(
              "Jan 15, 2025",
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Fustat",
                color: Color(0xFF9EA3A8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                booking.serviceName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  fontFamily: "Fustat",
                  color: Color(0xFF111111),
                ),
              ),
            ),
            const Text(
              "Category",
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Fustat",
                color: Color(0xFF9EA3A8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          "Qorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos.",
          style: TextStyle(
            fontSize: 14,
            fontFamily: "Fustat",
            color: Color(0xFF666666),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "${booking.price.toStringAsFixed(0)}\$",
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            fontFamily: "Fustat",
            color: Color(0xFF55C8F5),
          ),
        ),
      ],
    );
  }
}
