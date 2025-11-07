import 'package:flutter/material.dart';
import 'package:luxeli_app/core/routes/app_router.dart';
import 'package:luxeli_app/providers/app_provider.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppMultiProvider.providers,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Luxeli App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF0F1A2C),
          useMaterial3: true,
        ),
        initialRoute: '/',
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
