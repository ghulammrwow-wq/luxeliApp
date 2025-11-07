import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import 'dart:ui';

class OnboardingOverlay extends StatelessWidget {
  const OnboardingOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFF2D3F5D).withOpacity(0.85),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Stack(
          children: [
            // Content
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title with emoji
                    Text(
                      'Hi there 👋',
                      style: TextStyle(
                        fontFamily: 'Fustat',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 16),

                    // Description
                    Text(
                      'All your hotel services are now right here — easy to reach anytime.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fustat',
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 32),

                    // Button
                    GestureDetector(
                      onTap: () {
                        context.read<HomeProvider>().dismissOnboarding();
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF01286B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Alright, got it',
                          style: TextStyle(
                            fontFamily: 'Fustat',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 40),

                    // Arrow pointing down
                    CustomPaint(size: Size(60, 80), painter: ArrowPainter()),
                  ],
                ),
              ),
            ),

            // Highlight circle at bottom
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFF56C6FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path();

    // Start from top
    path.moveTo(size.width * 0.3, 0);

    // Curve down and to the right
    path.quadraticBezierTo(
      size.width * 0.2,
      size.height * 0.3,
      size.width * 0.5,
      size.height * 0.6,
    );

    // Curve more to point down
    path.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.8,
      size.width * 0.5,
      size.height,
    );

    canvas.drawPath(path, paint);

    // Arrow head
    final arrowPath = Path();
    arrowPath.moveTo(size.width * 0.4, size.height - 10);
    arrowPath.lineTo(size.width * 0.5, size.height);
    arrowPath.lineTo(size.width * 0.6, size.height - 10);

    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
