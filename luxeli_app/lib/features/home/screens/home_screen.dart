import 'package:flutter/material.dart';
import 'package:luxeli_app/features/home/widgets/content_header.dart';
import 'package:luxeli_app/features/home/widgets/latest_services_section.dart';
import 'package:luxeli_app/ui_components/bottom_nav/luxeli_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/activity_cards_section.dart';
import '../widgets/most_requested_section.dart';
import '../widgets/onboarding_overlay.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF2D3F5D),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                HomeAppBar(),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFF5F6FA),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      child: SingleChildScrollView(
                        physics: BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ContentHeader(),
                            SizedBox(height: 20),
                            ActivityCardsSection(),
                            SizedBox(height: 24),
                            LatestServicesSection(),
                            SizedBox(height: 24),
                            MostRequestedSection(),
                            SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: LuxeliBottomNavBar()),
          Consumer<HomeProvider>(
            builder: (context, provider, child) {
              if (provider.showOnboarding) {
                return OnboardingOverlay();
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}
