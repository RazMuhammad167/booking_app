import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/core/services/app_preferences_service.dart';

final appPreferencesServiceProvider = Provider<AppPreferencesService>(
  (ref) => AppPreferencesService(),
);

final onboardingSeenProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(appPreferencesServiceProvider);
  return service.isOnboardingSeen();
});
