import 'package:flutter/material.dart';
import 'package:luxeli_app/features/language_selection/provider/language_provider.dart';
import 'package:luxeli_app/features/language_selection/widgtes/language_bottom_sheet.dart';
import 'package:provider/provider.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize languages on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LanguageProvider>();
      // Removed the call to initializeLanguages since it doesn't exist
    });

    return Scaffold(
      body: Stack(
        children: [
          // Background image with blur
          _buildBlurredBackground(),

          // Blurred text overlay
          _buildBlurredContent(),

          // Bottom sheet with language selection
          Align(
            alignment: Alignment.bottomCenter,
            child: LanguageBottomSheet(),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurredBackground() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/background.jpg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.3),
            BlendMode.darken,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.white.withOpacity(0.8)],
            stops: [0.0, 0.7],
          ),
        ),
      ),
    );
  }

  Widget _buildBlurredContent() {
    return Positioned(
      top: 430,
      left: 24,
      right: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Blurred title
          Container(
            width: 150,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          SizedBox(height: 24),
          // Blurred subtitle
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }
}
