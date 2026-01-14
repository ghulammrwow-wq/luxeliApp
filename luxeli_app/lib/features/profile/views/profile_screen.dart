import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import '../providers/profile_provider.dart';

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
              // Dark blue background section
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 240,
                child: Container(
                  decoration: const BoxDecoration(color: Color(0xFF1A2B47)),
                  child: Stack(
                    children: [
                      // Circular background shapes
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
              ),

              // Content Layer
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Profile text and Logout button
                    Padding(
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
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
                    ),

                    // White card section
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
                            key: const ValueKey('profile_list_column'),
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
}

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(
      indent: 24,
      endIndent: 24,
      height: 1,
      thickness: 0.5,
      color: Color(0xFFF0F0F0),
    );
  }
}

class ProfileListItem extends StatelessWidget {
  final String icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  const ProfileListItem({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 15.0),
        child: Row(
          children: [
            CustomSvgIcon(
              assetPath: icon,
              width: 20,
              height: 20,
              color: const Color(0xFF222222),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF222222),
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Fustat',
                ),
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF9EA3A8),
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Fustat',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileLanguageItem extends StatelessWidget {
  final String icon;
  final String title;
  final String selectedValue;
  final ValueChanged<String?>? onChanged;

  const ProfileLanguageItem({
    super.key,
    required this.icon,
    required this.title,
    required this.selectedValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 6),
      child: Row(
        children: [
          CustomSvgIcon(
            assetPath: icon,
            width: 20,
            height: 20,
            color: const Color(0xFF222222),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF222222),
                fontWeight: FontWeight.w600,
                fontFamily: 'Fustat',
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedValue,
              icon: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF9EA3A8),
                  size: 20,
                ),
              ),
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF9EA3A8),
                fontWeight: FontWeight.w400,
                fontFamily: 'Fustat',
              ),
              onChanged: onChanged,
              items: <String>['English', 'Spanish', 'French', 'German']
                  .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  })
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileNotificationItem extends StatelessWidget {
  final String icon;
  final String title;

  const ProfileNotificationItem({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: [
          CustomSvgIcon(
            assetPath: icon,
            width: 20,
            height: 20,
            color: const Color(0xFF222222),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF222222),
                fontWeight: FontWeight.w600,
                fontFamily: 'Fustat',
              ),
            ),
          ),
          Consumer<ProfileProvider>(
            builder: (context, provider, _) {
              return Transform.scale(
                scale: 0.8,
                origin: const Offset(20, 0),
                child: Switch(
                  value: provider.notificationsEnabled,
                  onChanged: (newValue) {
                    provider.toggleNotifications(newValue);
                  },
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF66BB6A),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFFE0E0E0),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
