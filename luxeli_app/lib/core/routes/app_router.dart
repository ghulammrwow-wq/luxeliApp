import 'package:flutter/material.dart';
import 'package:luxeli_app/core/routes/app_routes.dart';
import 'package:luxeli_app/features/onboarding/screens/onboarding_screen.dart';
import 'package:luxeli_app/features/splash/views/splash_screen.dart';
import 'package:luxeli_app/features/language_selection/views/language_selection_screen.dart';
import 'package:luxeli_app/features/get_started/screens/get_started_main_screen.dart';
import 'package:luxeli_app/features/home/screens/home_screen.dart';
import 'package:luxeli_app/features/requests/screens/request_screen.dart';
import 'package:luxeli_app/features/housekeeping/views/housekeeping_screen.dart';
import 'package:luxeli_app/features/profile/views/profile_screen.dart';
// Add imports for other screens

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case AppRoutes.getStarted:
        return MaterialPageRoute(builder: (_) => const GetStartedMainScreen());
      case AppRoutes.connection:
        return MaterialPageRoute(builder: (_) => const GetStartedMainScreen());
      case AppRoutes.scanner:
        return MaterialPageRoute(builder: (_) => const GetStartedMainScreen());
      case AppRoutes.confirmation:
        return MaterialPageRoute(builder: (_) => const GetStartedMainScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.requests:
        return MaterialPageRoute(builder: (_) => const RequestScreen());
      case AppRoutes.housekeeping:
        return MaterialPageRoute(builder: (_) => const HousekeepingScreen());
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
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
