import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart' as app_provider;
import 'core/constants/app_config.dart';
import 'core/routes/app_router.dart';

import 'features/housekeeping/providers/items_needed_provider.dart';
import 'features/bookings/providers/booking_setting_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ...app_provider.AppMultiProvider.providers(AppConfig.dev),
        ChangeNotifierProvider(
          create: (_) => ItemsNeededProvider(AppConfig.dev),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingSettingProvider(AppConfig.dev),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luxeli App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
