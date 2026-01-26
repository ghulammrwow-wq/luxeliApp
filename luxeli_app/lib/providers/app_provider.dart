import 'package:luxeli_app/features/get_started/providers/app_provider.dart';
import 'package:luxeli_app/features/get_started/providers/language_provider.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/home/providers/home_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/notifications/providers/notification_provider.dart';
import 'package:luxeli_app/features/onboarding/providers/onboarding_provider.dart';
import 'package:luxeli_app/features/profile/providers/profile_provider.dart';
import 'package:luxeli_app/features/requests/providers/request_provider.dart';
import 'package:luxeli_app/features/splash/providers/splash_provider.dart';
import 'package:luxeli_app/features/cleaning_services/providers/cleaning_service_provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/specials/providers/specials_provider.dart';
import 'package:luxeli_app/features/activities/providers/activities_provider.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_items_provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_ui_provider.dart';
import 'package:luxeli_app/features/laundry/providers/laundry_ui_provider.dart';
import 'package:luxeli_app/features/requests/providers/request_ui_provider.dart';
import 'package:luxeli_app/features/get_started/providers/case2_ui_provider.dart';
import 'package:luxeli_app/features/get_started/providers/scanner_ui_provider.dart';
import 'package:luxeli_app/shared_widgets/providers/filter_ui_provider.dart';
import 'package:luxeli_app/shared_widgets/providers/flushbar_ui_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../core/constants/app_config.dart';

class AppMultiProvider {
  static List<SingleChildWidget> providers(AppConfig config) {
    return [
      ChangeNotifierProvider(create: (_) => SplashProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => OnboardingProvider()),
      ChangeNotifierProvider(create: (_) => GetStartedScreenProvider()),
      ChangeNotifierProvider(create: (_) => QRScannerProvider(config)),
      ChangeNotifierProvider(create: (_) => HomeProvider()),
      ChangeNotifierProvider(create: (_) => CleaningServiceProvider()),
      ChangeNotifierProvider(create: (_) => RequestProvider()),
      ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ChangeNotifierProvider(create: (_) => HousekeepingProvider(config)),
      ChangeNotifierProvider(create: (_) => HousekeepingItemsProvider()),
      ChangeNotifierProvider(create: (_) => BookingProvider(config)),
      ChangeNotifierProvider(create: (_) => SpecialsProvider(config)),
      ChangeNotifierProvider(create: (_) => ActivitiesProvider(config)),
      ChangeNotifierProvider(create: (_) => DeliveryProvider(config)),
      ChangeNotifierProvider(create: (_) => HousekeepingUIProvider()),
      ChangeNotifierProvider(create: (_) => FilterUIProvider()),
      ChangeNotifierProvider(create: (_) => LaundryUIProvider()),
      ChangeNotifierProvider(create: (_) => RequestUIProvider()),
      ChangeNotifierProvider(create: (_) => ScannerUIProvider()),
      ChangeNotifierProvider(create: (_) => Case2UIProvider()),
      ChangeNotifierProvider(create: (_) => FlushbarUIProvider()),
    ];
  }
}
