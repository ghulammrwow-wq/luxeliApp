import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';
import '../providers/home_provider.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 70,
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Consumer<HomeProvider>(
            builder: (context, provider, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavItem(
                    context,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    index: 0,
                    isActive: provider.selectedBottomNavIndex == 0,
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.content_paste_outlined,
                    activeIcon: Icons.content_paste,
                    label: 'Requests',
                    index: 1,
                    isActive: provider.selectedBottomNavIndex == 1,
                  ),

                  // Center Button
                  _buildCenterButton(context),

                  _buildNavItem(
                    context,
                    icon: Icons.access_time_outlined,
                    activeIcon: Icons.access_time,
                    label: 'Support',
                    index: 3,
                    isActive: provider.selectedBottomNavIndex == 3,
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'Profile',
                    index: 4,
                    isActive: provider.selectedBottomNavIndex == 4,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () {
        if (index == 1) {
          // Navigate to requests screen
          Navigator.pushNamed(context, AppRoutes.requests);
        } else if (index == 4) {
          // Navigate to profile screen
          Navigator.pushNamed(context, AppRoutes.profile);
        } else {
          context.read<HomeProvider>().setBottomNavIndex(index);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 24,
              color: isActive
                  ? Color(0xFF01286B)
                  : Colors.black.withValues(alpha: 0.4),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fustat',
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? Color(0xFF01286B)
                    : Colors.black.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.housekeeping);
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Color(0xFF01286B),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0xFF01286B).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.apps_rounded, size: 28, color: Colors.white),
      ),
    );
  }
}
