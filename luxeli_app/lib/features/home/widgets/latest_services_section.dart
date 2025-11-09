import 'package:flutter/material.dart';
import 'package:luxeli_app/features/services/service_screen.dart';
import 'package:luxeli_app/features/housekeeping/views/housekeeping_screen.dart';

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
                  label: 'Housekeeping',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const HousekeepingScreen(icon: Icons.cleaning_services_outlined)),
                    );
                  },
                ),
                SizedBox(width: 12),
                _buildServiceChip(
                  icon: Icons.delivery_dining_outlined,
                  label: 'Delivery',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ServiceScreen(
                          title: 'Delivery',
                          subtitle: 'Send or receive items quickly and safely.',
                          icon: Icons.delivery_dining_outlined,
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(width: 12),
                _buildServiceChip(
                  icon: Icons.local_laundry_service_outlined,
                  label: 'Laundry',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ServiceScreen(
                          title: 'Laundry',
                          subtitle: 'Get your clothes cleaned and returned.',
                          icon: Icons.local_laundry_service_outlined,
                        ),
                      ),
                    );
                  },
                ),
                _buildServiceChip(
                  icon: Icons.event_available_outlined,
                  label: 'Activities',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ServiceScreen(
                          title: 'Activities',
                          subtitle: 'Explore hotel activities and events.',
                          icon: Icons.event_available_outlined,
                        ),
                      ),
                    );
                  },
                ),
                _buildServiceChip(
                  icon: Icons.event_note_outlined,
                  label: 'Booking',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ServiceScreen(
                          title: 'Booking',
                          subtitle: 'Reserve services and amenities.',
                          icon: Icons.event_note_outlined,
                        ),
                      ),
                    );
                  },
                ),
                _buildServiceChip(
                  icon: Icons.star_border,
                  label: 'Special',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ServiceScreen(
                          title: 'Special',
                          subtitle: 'Special services and offers.',
                          icon: Icons.star_border,
                        ),
                      ),
                    );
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
