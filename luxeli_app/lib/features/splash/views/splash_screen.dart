import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Start the timer directly without needing the provider
    // The provider will be accessed in the App widget
    Future.delayed(const Duration(seconds: 3), () {
      // Check if the context is still mounted before navigating
      if (context.mounted) {
        // Navigate to the next screen
        Navigator.pushReplacementNamed(context, '/languageSelector');
      }
    });

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: AppColors.primaryDark,
            child: const Center(
              child: Text(
                'Luxeli App',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 2),
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
