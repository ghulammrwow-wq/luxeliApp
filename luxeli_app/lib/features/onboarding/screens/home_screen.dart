import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Luxeli Hotel'),
        backgroundColor: Color(0xFF1F2A44),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hotel, size: 80, color: Color(0xFF56C6FF)),
            SizedBox(height: 20),
            Text(
              'Welcome to Luxeli!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Your hotel experience starts here.',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF212121).withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
