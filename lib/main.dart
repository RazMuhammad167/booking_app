import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/auth/domain/entities/app_user.dart';
import 'features/appointments/domain/entities/appointment_booking.dart';
import 'features/appointments/domain/entities/appointment_slot.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/startup/presentation/views/app_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set up Hive
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(UserRoleAdapter());
  Hive.registerAdapter(AppUserAdapter());
  Hive.registerAdapter(AppointmentBookingAdapter());
  Hive.registerAdapter(AppointmentSlotAdapter());

  // Set up global error catcher
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Global Error Caught: ${details.exception}');
  };

  await NotificationService.instance.init();
  
  runApp(const ProviderScope(child: BookingApp()));
}

class BookingApp extends StatelessWidget {
  const BookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini SaaS Booking',
      theme: AppTheme.lightTheme,
      home: const AppLauncher(),
      builder: (context, child) {
        // Prevent scaling text too big and ensure a minimum screen size
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 0.8,
              maxScaleFactor: 1.2,
            ),
          ),
          child: child!,
        );
      },
    );
  }
}
