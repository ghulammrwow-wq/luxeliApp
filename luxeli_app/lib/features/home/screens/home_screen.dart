import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_images.dart';
import 'package:luxeli_app/features/home/widgets/content_header.dart';
import 'package:luxeli_app/features/home/widgets/latest_services_section.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import '../widgets/activity_cards_section.dart';
import '../widgets/most_requested_section.dart';
import '../widgets/onboarding_overlay.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF2D3F5D),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.homev4,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: Color(0xFF2D3F5D));
              },
            ),
          ),
          Builder(
            builder: (context) {
              final qrProvider = context.watch<QRScannerProvider>();
              final guestName = qrProvider.assignedGuest?.guestName;
              return Positioned(
                top: 70,
                left: 0,
                right: 0,
                child: Center(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Poppins',
                      ),
                      children: [
                        TextSpan(
                          text: guestName != null ? 'Welcome, ' : 'Welcome to ',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                        TextSpan(
                          text: guestName ?? 'Château Meridian',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Column(
            children: [
              const SizedBox(height: 100),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ContentHeader(),
                          const SizedBox(height: 16),
                          ActivityCardsSection(),
                          const SizedBox(height: 20),
                          LatestServicesSection(),
                          const SizedBox(height: 20),
                          MostRequestedSection(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Builder(
            builder: (context) {
              final provider = context.watch<HomeProvider>();
              if (provider.showOnboarding) {
                return const Positioned.fill(child: OnboardingOverlay());
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}
