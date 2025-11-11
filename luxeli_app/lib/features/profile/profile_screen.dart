import 'package:flutter/material.dart';

void main() => runApp(const ProfileApp());

class ProfileApp extends StatelessWidget {
  const ProfileApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile Screen Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // To be even closer to screenshot, add SF Pro fonts in pubspec and set fontFamily here
        scaffoldBackgroundColor: const Color(0xFFF7F7F8),
        // default visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const ProfileScreen(),
    );
  }
}

/// Pixel-focused, stateless Profile screen that replicates the provided design.
/// Class name: ProfileScreen (stateless only).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ---------- tweakable design constants ----------
  static const double horizontalPadding = 20;
  static const double sheetRadius = 28;
  static const Color headerBg = Color(0xFF1E2A44); // deep navy background
  static const Color headerAccent = Color(0xFF21324A);
  static const Color sheetBg = Colors.white;
  static const Color dividerColor = Color(0xFFF1F2F4);
  static const Color textPrimary = Color(0xFF111317);
  static const Color textMuted = Color(0xFF8B9297);
  static const Color accentRed = Color(0xFFD93B3B);
  static const Color toggleOn = Color(0xFF35C07E);
  // ------------------------------------------------

  Widget _logoutPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(20, 0, 0, 0),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.logout, color: Color(0xFFDF4B4B), size: 18),
          SizedBox(width: 8),
          Text(
            'Log out',
            style: TextStyle(
              color: Color(0xFFDF4B4B),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _listRow(IconData icon, String label, {Widget? trailing}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                child: Icon(icon, color: const Color(0xFF38434A), size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF222428),
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }

  Widget _trailingText(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF9DA3A8),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    // Header with large title and logout pill at top-right
    return Container(
      color: headerBg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          MediaQuery.of(context).padding.top + 18,
          horizontalPadding,
          22,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.02,
                ),
              ),
            ),
            _logoutPill(),
          ],
        ),
      ),
    );
  }

  Widget _roundedSheet(BuildContext context) {
    // The rounded white sheet overlapping the header
    return Container(
      // push it up so it overlaps the header
      margin: const EdgeInsets.only(top: -24),
      padding: const EdgeInsets.symmetric(vertical: 6),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(sheetRadius)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          // content list inside the sheet
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              children: [
                // First row: Name with value on right
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14.0,
                        horizontal: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            child: const Icon(
                              Icons.person_outline,
                              color: Color(0xFF38434A),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Name',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF222428),
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: Text(
                              'Yassine ZABIR',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF9DA3A8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: dividerColor),
                  ],
                ),

                // Re-usable rows for the next items (icons + right value)
                _listRow(
                  Icons.phone,
                  'Phone Number',
                  trailing: _trailingText('+212/56486234'),
                ),
                _listRow(
                  Icons.email_outlined,
                  'Email Address',
                  trailing: _trailingText('Email@gmail.com'),
                ),
                _listRow(
                  Icons.apartment,
                  'Hotel',
                  trailing: _trailingText('Hotel name'),
                ),
                _listRow(
                  Icons.meeting_room,
                  'Room Number',
                  trailing: _trailingText('304'),
                ),
                _listRow(
                  Icons.schedule,
                  'Check-in',
                  trailing: _trailingText('Jan 15, 10:30 AM'),
                ),
                _listRow(
                  Icons.schedule,
                  'Check-out',
                  trailing: _trailingText('Jan 15, 10:30 AM'),
                ),

                // Language row with arrow
                _listRow(
                  Icons.g_translate,
                  'Language',
                  trailing: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'English',
                          style: TextStyle(
                            color: Color(0xFF9DA3A8),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF9DA3A8),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                // Notifications row with toggle (toggle is visual only)
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14.0,
                        horizontal: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            child: const Icon(
                              Icons.notifications_none,
                              color: Color(0xFF38434A),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Notifications',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF222428),
                              ),
                            ),
                          ),
                          // Visual toggle: static (since stateless)
                          Container(
                            width: 44,
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: toggleOn,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: dividerColor),
                  ],
                ),

                // Terms & Conditions
                _listRow(Icons.description_outlined, 'Terms & Conditions'),
                _listRow(Icons.privacy_tip_outlined, 'Privacy Policy'),

                const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Build screen with header + rounded sheet below it
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      body: Column(
        children: [
          // Stack header and content to allow sheet to overlap
          Stack(
            clipBehavior: Clip.none,
            children: [
              _header(context),
              Positioned.fill(top: 100, child: _roundedSheet(context)),
            ],
          ),
        ],
      ),
    );
  }
}
