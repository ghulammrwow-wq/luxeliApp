import 'package:flutter/material.dart';
import 'package:luxeli_app/features/language_selection/provider/language_provider.dart';
import 'package:provider/provider.dart';

class LanguageBottomSheet extends StatelessWidget {
  const LanguageBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTitle(),
              SizedBox(height: 24),
              _buildLanguageOptions(context),
              SizedBox(height: 32),
              _buildConfirmButton(context),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'Choose Your Language',
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildLanguageOptions(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, provider, child) {
        // Simple implementation for language options
        return Column(
          children: [
            ListTile(
              title: Text('English'),
              trailing: Icon(Icons.check),
              onTap: () {
                // Simple selection logic
              },
            ),
            ListTile(
              title: Text('Français'),
              onTap: () {
                // Simple selection logic
              },
            ),
            ListTile(
              title: Text('العربية'),
              onTap: () {
                // Simple selection logic
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          // Navigate to onboarding screen after language selection
          Navigator.pushReplacementNamed(context, '/onboarding');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF003366),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        child: Text(
          'Confirm',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
