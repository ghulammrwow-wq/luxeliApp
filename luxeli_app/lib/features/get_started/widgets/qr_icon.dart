import 'package:flutter/material.dart';

class QrIcon extends StatelessWidget {
  const QrIcon({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      child: CustomPaint(painter: QrIconPainter()),
    );
  }
}

class QrIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFF56C6FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Draw outer frame corners
    final cornerLength = 12.0;

    // Top-left corner
    canvas.drawLine(Offset(8, 8), Offset(8 + cornerLength, 8), paint);
    canvas.drawLine(Offset(8, 8), Offset(8, 8 + cornerLength), paint);

    // Top-right corner
    canvas.drawLine(
      Offset(size.width - 8, 8),
      Offset(size.width - 8 - cornerLength, 8),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 8, 8),
      Offset(size.width - 8, 8 + cornerLength),
      paint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(8, size.height - 8),
      Offset(8 + cornerLength, size.height - 8),
      paint,
    );
    canvas.drawLine(
      Offset(8, size.height - 8),
      Offset(8, size.height - 8 - cornerLength),
      paint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(size.width - 8, size.height - 8),
      Offset(size.width - 8 - cornerLength, size.height - 8),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 8, size.height - 8),
      Offset(size.width - 8, size.height - 8 - cornerLength),
      paint,
    );

    // Draw QR code elements
    final fillPaint = Paint()
      ..color = Color(0xFF56C6FF)
      ..style = PaintingStyle.fill;

    // Small squares representing QR code pattern
    canvas.drawRect(Rect.fromLTWH(15, 15, 8, 8), fillPaint);
    canvas.drawRect(Rect.fromLTWH(37, 15, 8, 8), fillPaint);
    canvas.drawRect(Rect.fromLTWH(15, 37, 8, 8), fillPaint);
    canvas.drawRect(Rect.fromLTWH(37, 37, 8, 8), fillPaint);

    // Center pattern
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 4, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
