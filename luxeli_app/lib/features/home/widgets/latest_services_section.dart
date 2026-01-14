import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/features/home/providers/home_provider.dart';
import 'package:luxeli_app/features/home/models/activity_model.dart';
import 'package:luxeli_app/features/housekeeping/views/housekeeping_screen.dart';
import 'package:luxeli_app/features/specials/views/specials_screen.dart';
import 'package:luxeli_app/features/delivery/views/delivery_screen.dart';
import 'package:luxeli_app/features/laundry/views/laundry_screen.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen_list.dart';
import 'package:luxeli_app/features/activities/views/activities_screen.dart';

class LatestServicesSection extends StatelessWidget {
  const LatestServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Latest Services',
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<HomeProvider>(
            builder: (context, provider, child) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildServiceChip(
                      context,
                      icon: AppSvgIcons.whiteCleaningBucket,
                      label: 'Housekeeping',
                      category: ServiceCategory.housekeeping,
                      isSelected:
                          provider.selectedCategory ==
                          ServiceCategory.housekeeping,
                      onTap: () {
                        provider.setSelectedCategory(
                          ServiceCategory.housekeeping,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const HousekeepingScreen(
                              icon: Icons.cleaning_services_outlined,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildServiceChip(
                      context,
                      icon: AppSvgIcons.blueNoodles,
                      label: 'Delivery',
                      category: ServiceCategory.delivery,
                      isSelected:
                          provider.selectedCategory == ServiceCategory.delivery,
                      onTap: () {
                        provider.setSelectedCategory(ServiceCategory.delivery);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DeliveryScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildServiceChip(
                      context,
                      icon: AppSvgIcons.whiteLaundry,
                      label: 'Laundry',
                      category: ServiceCategory.laundry,
                      isSelected:
                          provider.selectedCategory == ServiceCategory.laundry,
                      onTap: () {
                        provider.setSelectedCategory(ServiceCategory.laundry);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LaundryScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildServiceChip(
                      context,
                      icon: AppSvgIcons.whiteSchoolBell,
                      label: 'Activities',
                      category: ServiceCategory.activities,
                      isSelected:
                          provider.selectedCategory ==
                          ServiceCategory.activities,
                      onTap: () {
                        provider.setSelectedCategory(
                          ServiceCategory.activities,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ActivitiesScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildServiceChip(
                      context,
                      icon: AppSvgIcons.blueCalendar,
                      label: 'Booking',
                      category: ServiceCategory.bookings,
                      isSelected:
                          provider.selectedCategory == ServiceCategory.bookings,
                      onTap: () {
                        provider.setSelectedCategory(ServiceCategory.bookings);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const BookingScreenList(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildServiceChip(
                      context,
                      icon: AppSvgIcons.blueSpecial,
                      label: 'Special',
                      category: ServiceCategory.specials,
                      isSelected:
                          provider.selectedCategory == ServiceCategory.specials,
                      onTap: () {
                        provider.setSelectedCategory(ServiceCategory.specials);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SpecialsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceChip(
    BuildContext context, {
    required String icon,
    required String label,
    required ServiceCategory category,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    // Determine background color and border style
    final Color bgColor = const Color(0xfff8f9fa);

    Widget content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomSvgIcon(
            assetPath: icon,
            width: 18,
            height: 18,
            color: Colors.black,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fustat',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: isSelected
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.black.withOpacity(0.8),
                  width: 1.2,
                ),
              ),
              child: content,
            )
          : DottedBorder(
              color: Colors.black.withOpacity(0.2),
              strokeWidth: 1,
              dashPattern: const [4, 4],
              borderType: BorderType.RRect,
              radius: const Radius.circular(12),
              padding: EdgeInsets.zero,
              child: content,
            ),
    );
  }
}
