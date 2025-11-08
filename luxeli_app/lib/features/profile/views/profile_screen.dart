import 'package:flutter/material.dart';
import 'package:luxeli_app/features/profile/widgets/profile_items.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool notificationsEnabled = true;
  String language = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A4D),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Inter',
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.logout,
                      color: Color(0xFFE53935),
                      size: 20,
                    ),
                    label: const Text(
                      'Log out',
                      style: TextStyle(
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        fontFamily: 'Inter',
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      elevation: 0,
                      minimumSize: const Size(100, 40),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  children: [
                    ProfileItem(
                      icon: Icons.person_outline,
                      label: 'Name',
                      value: 'Yassine ZABIR',
                    ),
                    ProfileItem(
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      value: '+212/56486234',
                    ),
                    ProfileItem(
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: 'Email@gmail.com',
                    ),
                    ProfileItem(
                      icon: Icons.apartment_outlined,
                      label: 'Hotel',
                      value: 'Hotel name',
                    ),
                    ProfileItem(
                      icon: Icons.meeting_room_outlined,
                      label: 'Room Numbe',
                      value: '304',
                    ),
                    ProfileItem(
                      icon: Icons.access_time_outlined,
                      label: 'Check-in',
                      value: 'Jan 15, 10:30 AM',
                    ),
                    ProfileItem(
                      icon: Icons.access_time_outlined,
                      label: 'Check-out',
                      value: 'Jan 15, 10:30 AM',
                    ),
                    // Language with dropdown arrow
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.language_outlined,
                                color: Color(0xFF1E2A4D),
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Language',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: Color(0xFF1E2A4D),
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                language,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                  color: Color(0xFF7B7B7B),
                                  fontFamily: 'Inter',
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF7B7B7B),
                                size: 24,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 24,
                      endIndent: 24,
                    ),
                    // Notifications with switch
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.notifications_none,
                                color: Color(0xFF1E2A4D),
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Notifications',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: Color(0xFF1E2A4D),
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: notificationsEnabled,
                            activeThumbColor: const Color(0xFF4CAF50),
                            onChanged: (value) {
                              setState(() {
                                notificationsEnabled = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 24,
                      endIndent: 24,
                    ),
                    // Terms & Conditions
                    ProfileItem(
                      icon: Icons.description_outlined,
                      label: 'Terms & Conditions',
                      value: '',
                      showDivider: false,
                    ),
                    // Privacy Policy
                    ProfileItem(
                      icon: Icons.verified_user_outlined,
                      label: 'Privacy Policy',
                      value: '',
                      showDivider: false,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
