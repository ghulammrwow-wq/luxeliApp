import 'package:flutter/material.dart';

class HousekeepingScreen extends StatelessWidget {
  const HousekeepingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Housekeeping'),
        backgroundColor: Color(0xFF1F2A44),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cleaning_services, size: 80, color: Color(0xFF56C6FF)),
            SizedBox(height: 20),
            Text(
              'Housekeeping Services',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Request housekeeping services here.',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF212121).withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}