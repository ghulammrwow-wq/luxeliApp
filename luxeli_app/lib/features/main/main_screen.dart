import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/home/screens/home_screen.dart';
import 'package:luxeli_app/features/requests/screens/request_screen.dart';
import 'package:luxeli_app/features/support/support_screen.dart';
import 'package:luxeli_app/features/profile/views/profile_screen.dart';
import 'package:luxeli_app/features/home/providers/home_provider.dart';
import 'package:luxeli_app/features/housekeeping/views/housekeeping_screen.dart';
import 'package:luxeli_app/ui_components/widgets/svg_icon.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, homeProvider, child) {
        final int selectedIndex = homeProvider.selectedBottomNavIndex;

        // Define the screens for each tab
        Widget screen;
        switch (selectedIndex) {
          case 0: // Home
            screen = HomeScreen();
            break;
          case 1: // Requests
            screen = RequestScreen();
            break;
          case 2: // Center button (placeholder, we'll handle it in the onTap)
            screen = HomeScreen();
            break;
          case 3: // Support
            screen = HomeScreen(); // We'll show a snackbar for support
            break;
          case 4: // Profile
            screen = ProfileScreen();
            break;
          default:
            screen = HomeScreen();
        }

        return Scaffold(
          body: screen,
          bottomNavigationBar: Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  'assets/images/svgicons/home-04.svg',
                  'Home',
                  0,
                  homeProvider,
                ),
                _buildNavItem(
                  context,
                  'assets/images/svgicons/file-02.svg',
                  'Requests',
                  1,
                  homeProvider,
                ),
                _buildCenterButton(context, homeProvider),
                _buildNavItem(
                  context,
                  'assets/images/svgicons/status_error.svg',
                  'Support',
                  3,
                  homeProvider,
                ),
                _buildNavItem(
                  context,
                  'assets/images/svgicons/user-circle.svg',
                  'Profile',
                  4,
                  homeProvider,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    String svgAsset,
    String label,
    int index,
    HomeProvider homeProvider,
  ) {
    final bool isSelected = homeProvider.selectedBottomNavIndex == index;

    return GestureDetector(
      onTap: () {
        if (index == 3) {
          // Handle support tab with snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Support feature coming soon!'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          homeProvider.setBottomNavIndex(index);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              child: SvgIcon(
                assetName: svgAsset,
                color: isSelected
                    ? Color(0xFF4195BF)
                    : Color(0xFF212121).withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Color(0xFF4195BF)
                    : Color(0xFF212121).withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterButton(BuildContext context, HomeProvider homeProvider) {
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
        width: 60,
        height: 60,
        margin: EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          color: Color(0xFF1F2A44),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          width: 24,
          height: 24,
          child: SvgIcon(
            assetName: 'assets/images/svgicons/menu-square.svg',
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
