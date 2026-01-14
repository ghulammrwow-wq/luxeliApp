import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/profile/widgets/profile_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Consumer<QRScannerProvider>(
        builder: (context, qrProvider, _) {
          final guest = qrProvider.assignedGuest;
          final room = qrProvider.scannedRoom;

          return Stack(
            children: [
              _buildBackground(),
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, qrProvider),
                    Expanded(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Column(
                            children: [
                              ProfileListItem(
                                icon: AppSvgIcons.userCircle,
                                title: 'Name',
                                value: guest?.guestName ?? 'Guest Name',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.calling,
                                title: 'Phone Number',
                                value: guest?.guestPhone ?? '+212/56486234',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.mail,
                                title: 'Email Address',
                                value: guest?.guestEmail ?? 'Email@gmail.com',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.hotel,
                                title: 'Hotel',
                                value: room?.roomName != null
                                    ? 'Luxeli Hotel'
                                    : 'Hotel name',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.housekeeping,
                                title: 'Room Number',
                                value: room?.roomName ?? '304',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.blackClock,
                                title: 'Check-in',
                                value:
                                    guest?.formattedCheckIn ??
                                    'Jan 15, 10:30 AM',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.blackClock,
                                title: 'Check-out',
                                value:
                                    guest?.formattedCheckOut ??
                                    'Jan 15, 10:30 AM',
                              ),
                              const ProfileDivider(),
                              ProfileLanguageItem(
                                icon: AppSvgIcons.language,
                                title: 'Language',
                                selectedValue: 'English',
                                onChanged: (val) {},
                              ),
                              const ProfileDivider(),
                              const ProfileNotificationItem(
                                icon: AppSvgIcons.bell,
                                title: 'Notifications',
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.term,
                                title: 'Terms & Conditions',
                                onTap: () {},
                              ),
                              const ProfileDivider(),
                              ProfileListItem(
                                icon: AppSvgIcons.privacy,
                                title: 'Privacy Policy',
                                onTap: () {},
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 240,
      child: Container(
        decoration: const BoxDecoration(color: Color(0xFF1A2B47)),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3E5C).withAlpha(100),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              left: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3E5C).withAlpha(100),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, QRScannerProvider qrProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 12, 24, 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              fontFamily: 'Fustat',
            ),
          ),
          GestureDetector(
            onTap: () {
              qrProvider.resetScanner();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/onboarding',
                (route) => false,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomSvgIcon(
                    assetPath: AppSvgIcons.redLogout,
                    width: 18,
                    height: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Log out',
                    style: TextStyle(
                      color: Color(0xFFEC1C2C),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Fustat',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
