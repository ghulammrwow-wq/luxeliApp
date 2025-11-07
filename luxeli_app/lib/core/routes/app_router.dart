import 'package:flutter/material.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';
import 'package:luxeli_app/features/onboarding/screens/onboarding_screen.dart';
import 'package:luxeli_app/features/onboarding/screens/home_screen.dart';
import 'package:luxeli_app/features/splash/views/splash_screen.dart';
import 'package:luxeli_app/features/language_selection/views/language_selection_screen.dart';
import 'package:luxeli_app/features/get_started/screens/get_started_screen.dart';
import 'package:luxeli_app/features/get_started/screens/connection_screen.dart';
import 'package:luxeli_app/features/get_started/screens/scanner_screen.dart';
// Add imports for other screens

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case AppRoutes.getStarted:
        return MaterialPageRoute(builder: (_) => const GetStartedScreen());
        break;
      case AppRoutes.connection:
        return MaterialPageRoute(builder: (_) => const ConnectionScreen());
        break;
      case AppRoutes.scanner:
        return MaterialPageRoute(builder: (_) => const ScannerScreen());
        break;
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.languageSelector:
        return MaterialPageRoute(
          builder: (_) => const LanguageSelectionScreen(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
