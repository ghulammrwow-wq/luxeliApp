import 'package:flutter/material.dart';

class QrIcon extends StatelessWidget {
  const QrIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(children: [Icon(Icons.qr_code, color: Colors.white, size: 24)]);
  }
}
