import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_colors.dart';
import 'package:luxeli_app/core/constants/app_images.dart';
import 'package:luxeli_app/features/splash/providers/splash_provider.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
    splashProvider.startTimer(context);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Use a colored container as background since we don't have the asset yet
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
                // Image.asset(AppImages., width: 200, height: 200),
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
