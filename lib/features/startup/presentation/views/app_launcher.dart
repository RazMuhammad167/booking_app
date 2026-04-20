import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/features/auth/presentation/views/auth_wrapper.dart';
import 'package:booking_app/features/startup/presentation/providers/startup_providers.dart';
import 'package:booking_app/features/startup/presentation/views/onboarding_screen.dart';
import 'package:booking_app/features/startup/presentation/views/splash_screen.dart';

class AppLauncher extends ConsumerStatefulWidget {
  const AppLauncher({super.key});

  @override
  ConsumerState<AppLauncher> createState() => _AppLauncherState();
}

class _AppLauncherState extends ConsumerState<AppLauncher> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (!mounted) {
        return;
      }

      setState(() {
        _showSplash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const SplashScreen();
    }

    final onboardingState = ref.watch(onboardingSeenProvider);
    return onboardingState.when(
      data: (seen) => seen ? const AuthWrapper() : const OnboardingScreen(),
      loading: () => const SplashScreen(),
      error: (error, stackTrace) => const AuthWrapper(),
    );
  }
}
