import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:luxeli_app/features/splash/providers/splash_provider.dart';
import 'package:luxeli_app/features/language_selection/provider/language_provider.dart';
import 'package:luxeli_app/features/onboarding/providers/onboarding_provider.dart';
import 'package:luxeli_app/features/get_started/providers/app_provider.dart';

class AppMultiProvider {
  static List<SingleChildWidget> get providers {
    return [
      ChangeNotifierProvider(create: (_) => SplashProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => OnboardingProvider()),
      ChangeNotifierProvider(create: (_) => AppProvider()),
    ];
  }
}
