import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/shared_widgets/custom_success_dialog.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/specials/providers/specials_provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/items_needed_provider.dart';

class ConfirmInfoScreen extends StatelessWidget {
  const ConfirmInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 6),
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
                    _buildTopBar(context),
                    const Divider(height: 1, thickness: 1),
                    const SizedBox(height: 16),
                    _buildHeading(),
                    const SizedBox(height: 24),
                    _buildInfoCard(context),
                    const Spacer(),
                    _buildBottomButton(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
      child: Row(
        children: [
          const Spacer(),
          const Text(
            "Let's Confirm Your Stay",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF222222),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7F8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.close,
                color: Color(0xFF8A9096),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeading() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Confirm your\ninformation",
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              height: 1.02,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Please verify that the details below match\nyour booking before continuing.",
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF9EA3A8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xffFBFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE9EAEC)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Builder(
          builder: (context) {
            final provider = context.watch<QRScannerProvider>();
            final guest = provider.assignedGuest;

            if (guest == null) {
              return const Center(
                child: Text('No guest information available'),
              );
            }

            return Column(
              children: [
                _buildInfoRow(
                  AppSvgIcons.userCircle,
                  'Full Name',
                  guest.guestName,
                ),

                _buildInfoRow(
                  AppSvgIcons.calling,
                  'Phone Number',
                  guest.guestPhone,
                ),

                _buildInfoRow(
                  AppSvgIcons.whiteCalendar,
                  'Check In',
                  guest.formattedCheckIn,
                ),

                _buildInfoRow(
                  AppSvgIcons.whiteCalendar,
                  'Check Out',
                  guest.formattedCheckOut,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String iconPath, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CustomSvgIcon(
            assetPath: iconPath,
            width: 18,
            height: 18,
            color: const Color(0xFF5F666B),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B6F73)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        28,
        16,
        28,
        16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: CustomButton(
        text: "It's me",
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              return CustomSuccessDialog(
                icon: CustomSvgIcon(
                  assetPath: AppSvgIcons.greenCheck,
                  height: 80,
                ),
                title: 'Verification successful',
                message:
                    'Your identity has been confirmed. You can now start using the hotel app and access all services.',
                buttonText: 'Start using the app',
                onOkPressed: () {
                  final qrProvider = Provider.of<QRScannerProvider>(
                    context,
                    listen: false,
                  );
                  final housekeepingProvider =
                      Provider.of<HousekeepingProvider>(context, listen: false);
                  housekeepingProvider.setAccessToken(qrProvider.roomToken);

                  final specialsProvider = Provider.of<SpecialsProvider>(
                    context,
                    listen: false,
                  );
                  specialsProvider.setAccessToken(qrProvider.roomToken);
                  if (qrProvider.scannedRoom?.partnerId != null) {
                    specialsProvider.setPartnerId(
                      qrProvider.scannedRoom!.partnerId,
                    );
                  }

                  final bookingProvider = Provider.of<BookingProvider>(
                    context,
                    listen: false,
                  );
                  bookingProvider.setAccessToken(qrProvider.roomToken);

                  // Set token for ItemsNeededProvider
                  final itemsNeededProvider = Provider.of<ItemsNeededProvider>(
                    context,
                    listen: false,
                  );
                  itemsNeededProvider.setAccessToken(qrProvider.roomToken);
                  // Fix: Also set partnerId so we can fetch items later
                  if (qrProvider.scannedRoom?.partnerId != null) {
                    itemsNeededProvider.setPartnerId(
                      qrProvider.scannedRoom!.partnerId,
                    );
                  }

                  Navigator.of(context).pop();
                  Navigator.pushReplacementNamed(context, '/home');
                },
              );
            },
          );
        },
      ),
    );
  }
}
