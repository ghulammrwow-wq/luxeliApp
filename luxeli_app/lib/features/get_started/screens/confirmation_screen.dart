import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/hotel_images_grid.dart';
import '../widgets/hotel_logo.dart';
import '../widgets/primary_button.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Background with images
            Column(
              children: [
                HotelImagesGrid(),
                SizedBox(height: 65),
                HotelLogo(),
                SizedBox(height: 20),
                _buildBackgroundContent(),
              ],
            ),

            // Blur overlay
            Positioned.fill(
              child: Container(color: Color(0xFF1F2A44).withValues(alpha: 0.6)),
            ),

            // Modal card
            Positioned(
              left: 20,
              right: 20,
              top: 506,
              child: _buildModal(context),
            ),

            // Home indicator
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 134,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 31),
      child: Column(
        children: [
          Text(
            'Manage Your Stay in One Tap',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: Colors.black,
              height: 1.32,
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Your all-in-one hotel app for room services, bookings, and personalized experiences.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Color(0xFF212121).withValues(alpha: 0.6),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModal(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 8),

          // Success Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Color(0xFF4CAF50),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 50, color: Colors.white),
          ),

          SizedBox(height: 20),

          // Title
          Text(
            'Check-in Successful!',
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.black,
              height: 1.39,
            ),
          ),

          SizedBox(height: 16),

          // Description
          Text(
            'You have been successfully checked in to your room. Enjoy your stay!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Color(0xFF212121).withValues(alpha: 0.6),
              height: 1.4,
            ),
          ),

          SizedBox(height: 28),

          // Continue button
          PrimaryButton(
            text: 'Continue to Home',
            onPressed: () {
              context.read<AppProvider>().navigateToHome();
              // Navigate to home screen
              Navigator.of(context).pushReplacementNamed('/home');
            },
            width: 318,
          ),
        ],
      ),
    );
  }
}
