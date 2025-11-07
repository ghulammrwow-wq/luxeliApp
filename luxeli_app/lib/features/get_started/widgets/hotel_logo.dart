import 'package:flutter/material.dart';

class HotelLogo extends StatelessWidget {
  const HotelLogo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 55,
      height: 78,
      decoration: BoxDecoration(
        color: Color(0xFF56C6FF).withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(Icons.home_rounded, size: 40, color: Color(0xFF56C6FF)),
      ),
    );
  }
}
