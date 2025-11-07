import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/app_state_model.dart';
import 'get_started_screen.dart';
import 'connection_screen.dart';
import 'scanner_screen.dart';
import 'confirmation_screen.dart';

class GetStartedMainScreen extends StatelessWidget {
  const GetStartedMainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        switch (appProvider.currentScreen) {
          case AppScreen.connection:
            return const ConnectionScreen();
          case AppScreen.scanner:
            return const ScannerScreen();
          case AppScreen.confirmation:
            return const ConfirmationScreen();
          case AppScreen.home:
            // Navigate to home route directly
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed('/home');
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          default:
            return const GetStartedScreen();
        }
      },
    );
  }
}