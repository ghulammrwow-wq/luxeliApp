import 'package:flutter/material.dart';
import 'dart:math' as math;

class ScannerFrame extends StatelessWidget {
  const ScannerFrame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      height: 350,
      child: Stack(
        children: [
          // Overlay with hole
          CustomPaint(size: Size(350, 350), painter: ScannerOverlayPainter()),

          // Corner indicators
          _buildCorners(),

          // Scanning line animation
          _buildScanLine(),
        ],
      ),
    );
  }

  Widget _buildCorners() {
    return Stack(
      children: [
        // Top-left corner
        Positioned(left: 20, top: 80, child: _buildCorner(topLeft: true)),

        // Top-right corner
        Positioned(right: 20, top: 80, child: _buildCorner(topRight: true)),

        // Bottom-left corner
        Positioned(left: 20, bottom: 80, child: _buildCorner(bottomLeft: true)),

        // Bottom-right corner
        Positioned(
          right: 20,
          bottom: 80,
          child: _buildCorner(bottomRight: true),
        ),
      ],
    );
  }

  Widget _buildCorner({
    bool topLeft = false,
    bool topRight = false,
    bool bottomLeft = false,
    bool bottomRight = false,
  }) {
    return Container(
      width: 34,
      height: 34,
      child: CustomPaint(
        painter: CornerPainter(
          topLeft: topLeft,
          topRight: topRight,
          bottomLeft: bottomLeft,
          bottomRight: bottomRight,
        ),
      ),
    );
  }

  Widget _buildScanLine() {
    return Positioned(
      left: 20,
      right: 20,
      top: 175,
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, Color(0xFFCD3C14), Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Color(0xFFDADADA).withOpacity(0.25);

    // Draw the full overlay
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CornerPainter extends CustomPainter {
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  CornerPainter({
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    if (topLeft) {
      canvas.drawLine(Offset(2, 0), Offset(2, size.height), paint);
      canvas.drawLine(Offset(0, 2), Offset(size.width, 2), paint);
    } else if (topRight) {
      canvas.drawLine(
        Offset(size.width - 2, 0),
        Offset(size.width - 2, size.height),
        paint,
      );
      canvas.drawLine(Offset(0, 2), Offset(size.width, 2), paint);
    } else if (bottomLeft) {
      canvas.drawLine(Offset(2, 0), Offset(2, size.height), paint);
      canvas.drawLine(
        Offset(0, size.height - 2),
        Offset(size.width, size.height - 2),
        paint,
      );
    } else if (bottomRight) {
      canvas.drawLine(
        Offset(size.width - 2, 0),
        Offset(size.width - 2, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(0, size.height - 2),
        Offset(size.width, size.height - 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
