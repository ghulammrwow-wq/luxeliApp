import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/hotel_images_grid.dart';
import '../widgets/hotel_logo.dart';
import '../widgets/primary_button.dart';
import '../widgets/qr_icon.dart';

class ConnectionScreen extends StatelessWidget {
  const ConnectionScreen({super.key});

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
              child: Container(
                color: Color(0xFF1F2A44).withValues(alpha: 0.6),
              ),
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
          
          // QR Icon
          QrIcon(),
          
          SizedBox(height: 12),
          
          // Title
          Text(
            'Scan your room QR',
            style: TextStyle(
              fontFamily: 'Fustat',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
              height: 1.39,
            ),
          ),
          
          SizedBox(height: 16),
          
          // Description
          Text(
            'Scan the QR code placed in your room to start your check-in and access hotel services instantly.',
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
          
          // Scan button
          PrimaryButton(
            text: 'Scan',
            onPressed: () {
              context.read<AppProvider>().navigateToScanner();
            },
            width: 318,
          ),
          
          // Close button
          Positioned(
            top: 20,
            right: 16,
            child: GestureDetector(
              onTap: () {
                context.read<AppProvider>().closeModal();
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Color(0xFFFBFAFA),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Color(0xFFF6F3F2),
                    width: 0.636,
                  ),
                ),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.black54,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}