import 'package:flutter/material.dart';

import '../widgets/hotel_images_grid.dart';
import '../widgets/hotel_logo.dart';
import '../../../shared_widgets/custom_button.dart';
import '../../../shared_widgets/custom_success_dialog.dart';
import '../widgets/qr_icon.dart';
import 'scanner_screen.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          HotelImagesGrid(),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 218),
                  SizedBox(height: 65),
                  HotelLogo(),
                  SizedBox(height: 20),
                  _buildContent(),
               //   Spacer(),
                   SizedBox(height: 40),
                  _buildPrivacyText(),
                  SizedBox(height: 20),
                  _buildGetStartedButton(context),
                  SizedBox(height: 20),
                  SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 31),
      child: Column(
        children: [
          Image.asset(
         'assets/images/bluehome.png',   // Apni image ka path yahan dalen
          height: 78,  // Height according to need
          width: 55,   // Width according to need
          fit: BoxFit.contain,
        ),
        SizedBox(height: 20),
          Text(
            'Manage Your\nStay in One Tap',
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

  Widget _buildPrivacyText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 54),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(
            fontFamily: 'Fustat',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFF212121).withValues(alpha: 0.6),
            height: 1.4,
          ),
          children: [
            TextSpan(text: 'By continuing, you agree to our '),
            TextSpan(
              text: 'Privacy Policy',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFF212121),
              ),
            ),
            TextSpan(text: ' and '),
            TextSpan(
              text: 'Terms of Service',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFF212121),
              ),
            ),
            TextSpan(text: '.'),
          ],
        ),
      ),
    );
  }

  Widget _buildGetStartedButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CustomButton(
        text: 'Get Started',
        onPressed: () {
          CustomSuccessDialog.show(
            context,

            icon: const QrIcon(),
            title: 'Scan your room QR',
            message:
                'Scan the QR code placed in your room to start your check-in and access hotel services instantly.',
            buttonText: 'Scan',
            showCloseButton: true,
            onOkPressed: () {
              Navigator.pop(context);

              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => Container(
                  height: MediaQuery.of(context).size.height * 0.9,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: const ScannerScreen(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
