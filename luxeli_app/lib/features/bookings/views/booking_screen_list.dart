import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_request_list.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_list_sheet.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_filter_dialog.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/core/constants/app_images.dart';

class BookingScreenList extends StatelessWidget {
  const BookingScreenList({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);

    // Fetch bookings if not already initialized
    if (!bookingProvider.isInitialized && !bookingProvider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        bookingProvider.fetchBookings();
      });
    }

    const Color themeHeaderColor = Color(0xFFF6F7F8);

    return Scaffold(
      backgroundColor: themeHeaderColor,
      body: SafeArea(
        child: Column(
          children: [
            ServiceHeader(
              backTitle: "Bookings",
              title: "Booking service",
              description: "Book your favorite services for a perfect stay.",
              imagePath: AppImages.bookingHeader,
              onBack: () {
                Navigator.of(context).pop();
              },
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Fustat",
                              color: Color(0xFF333333),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF6F7F8),
                              shape: BoxShape.circle,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                CustomFilterDialog.show(context);
                              },
                              child: const CustomSvgIcon(
                                assetPath: AppSvgIcons.filterVertical,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: bookingProvider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : bookingProvider.bookings.isNotEmpty
                          ? BookingRequestList(
                              bookings: bookingProvider.bookings,
                            )
                          : _buildNoRequestsState(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CustomButton(
                onPressed: () => BookingServiceListSheet.show(context),
                label: 'Add new request',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2F4),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD9EEFB), width: 2),
            ),
            child: const CustomSvgIcon(
              assetPath: AppSvgIcons.blueCalendar,
              height: 22,
              width: 22,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No booking requests available',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF9E9E9E),
              fontFamily: "Fustat",
            ),
          ),
        ],
      ),
    );
  }
}
