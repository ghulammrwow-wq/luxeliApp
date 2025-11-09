import 'package:flutter/material.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';

class LatestServicesSection extends StatelessWidget {
  const LatestServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Latest Services',
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildServiceChip(
                  icon: Icons.cleaning_services_outlined,
                  label: 'Cleaning',
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.cleaningServices);
                  },
                ),
                SizedBox(width: 12),
                _buildServiceChip(
                  icon: Icons.delivery_dining_outlined,
                  label: 'Delivery',
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.requests);
                  },
                ),
                SizedBox(width: 12),
                _buildServiceChip(
                  icon: Icons.local_laundry_service_outlined,
                  label: 'Laundry',
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.requests);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.black),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fustat',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
