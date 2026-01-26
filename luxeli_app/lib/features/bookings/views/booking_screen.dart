import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_request_list.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_list_sheet.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

// Re-exporting shared widgets for backward compatibility and to minimize import changes in other features
export 'package:luxeli_app/features/bookings/widgets/booking_shared_widgets.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BookingProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.fetchBookings(),
                color: Colors.transparent,
                backgroundColor: Colors.transparent,
                notificationPredicate: (notification) => true,
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.bookings.isNotEmpty
                    ? BookingRequestList(bookings: provider.bookings)
                    : SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: _buildNoRequestsState(),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Bookings",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              fontFamily: "Fustat",
              color: Color(0xFF111111),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 24,
                color: Color(0xFF8A9096),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: Color(0xFF9EA3A8),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "No bookings yet",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFamily: "Fustat",
              color: Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Book your favorite services to enjoy your stay.",
            style: TextStyle(
              fontSize: 14,
              fontFamily: "Fustat",
              color: Color(0xFF9EA3A8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(color: Colors.white),
      child: CustomButton(
        onPressed: () => BookingServiceListSheet.show(context),
        label: "Create new booking request",
      ),
    );
  }
}
