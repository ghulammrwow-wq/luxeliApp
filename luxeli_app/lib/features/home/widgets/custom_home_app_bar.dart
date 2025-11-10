import 'package:flutter/material.dart';
import 'package:luxeli_app/core/constants/app_images.dart';

class CustomHomeAppBar extends StatelessWidget {
  final bool showWelcomeNote;

  const CustomHomeAppBar({super.key, this.showWelcomeNote = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.homev4,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF2D3F5D), Color(0xFF1F2A44)],
                    ),
                  ),
                );
              },
            ),
          ),
          if (showWelcomeNote)
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              left: 0,
              right: 0,
              child: Center(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    children: [
                      TextSpan(
                        text: 'Welcome to ',
                        style: TextStyle(color: Colors.grey.shade300),
                      ),
                      TextSpan(
                        text: 'Château Meridian',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
