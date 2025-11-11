import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';
import 'package:luxeli_app/features/housekeeping/views/housekeeping_screen.dart';
import 'package:luxeli_app/features/home/providers/home_provider.dart';
import 'package:luxeli_app/features/home/screens/home_screen.dart';
import 'package:luxeli_app/features/requests/screens/request_screen.dart';
import 'package:luxeli_app/features/profile/views/profile_screen.dart';

class LuxeliBottomNavBar extends StatelessWidget {
  const LuxeliBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    // Define screens for navigation items that have screens
    final screens = [
      const HomeScreen(), // Index 0
      const RequestScreen(), // Index 1
      const HomeScreen(), // Support placeholder - Index 2
      const ProfileScreen(), // Index 3
    ];

    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: _getCurrentScreen(provider.selectedBottomNavIndex),
          bottomNavigationBar: Container(
            width: 388,
            height: 78,
            decoration: BoxDecoration(color: Colors.white),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 350,
                  padding: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(color: Colors.white),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Home
                      _buildNavItem(
                        context,
                        iconData: Icons.home,
                        label: 'Home',
                        index: 0,
                      ),

                      // Requests
                      _buildNavItem(
                        context,
                        iconData: Icons.content_paste,
                        label: 'Requests',
                        index: 1,
                      ),

                      // Center Circle Button
                      _buildCenterButton(context),

                      // Support
                      _buildNavItem(
                        context,
                        iconData: Icons.support,
                        label: 'Support',
                        index: 3,
                      ),

                      // Profile
                      _buildNavItem(
                        context,
                        iconData: Icons.person,
                        label: 'Profile',
                        index: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _getCurrentScreen(int index) {
    // Map indices to screens
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const RequestScreen();
      case 4:
        return const ProfileScreen();
      default:
        // For support (index 3) and other cases, return HomeScreen as fallback
        return const HomeScreen();
    }
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData iconData,
    required String label,
    required int index,
  }) {
    final homeProvider = context.watch<HomeProvider?>();
    final int selectedIndex = homeProvider?.selectedBottomNavIndex ?? 0;

    final bool isActive = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        // Handle navigation based on the index
        switch (index) {
          case 0: // Home
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (route) => route.isFirst,
            );
            break;
          case 1: // Requests
            Navigator.pushNamed(context, AppRoutes.requests);
            break;
          case 3: // Support
            // Handle support navigation if needed
            // For now, we'll show a snackbar indicating this feature is not implemented
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Support feature coming soon!')),
            );
            break;
          case 4: // Profile
            Navigator.pushNamed(context, AppRoutes.profile);
            break;
          default:
            // Update the home provider for other tabs
            if (homeProvider != null) {
              homeProvider.setBottomNavIndex(index);
            }
        }
      },
      child: Transform.translate(
        // Move entire icon-text pair up by 8 pixels
        offset: Offset(0, -8),
        child: SizedBox(
          width: 55,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 22,
                padding: const EdgeInsets.all(1.83),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Icon(
                  iconData,
                  size: 22,
                  color: isActive
                      ? Color(0xFF4195BF)
                      : Color(0xFF212121).withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? Color(0xFF4195BF)
                      : Color(0xFF212121).withValues(alpha: 0.6),
                  fontSize: 11,
                  fontFamily: 'Poppins',
                  height: 0.13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => const AddRequestOptionsModal(),
        );
      },
      child: Container(
        width: 55,
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 52,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 53.76,
                    padding: const EdgeInsets.all(14),
                    decoration: ShapeDecoration(
                      color: Color(0xFF1F2A44),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 3,
                          strokeAlign: BorderSide.strokeAlignOutside,
                          color: Colors.white,
                        ),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      shadows: [
                        BoxShadow(
                          color: Color(0x19161A1D),
                          blurRadius: 64,
                          offset: Offset(0, 0),
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.apps_rounded,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
