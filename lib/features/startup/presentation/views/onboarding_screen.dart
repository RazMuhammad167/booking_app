import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/features/startup/presentation/providers/startup_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isSubmitting = false;

  static const _pages = [
    _OnboardingContent(
      title: 'Expert Consultations',
      description: 'Connect with top-rated Doctors and Professional Consultants in just a few taps.',
      icon: Icons.personal_injury_rounded,
      mainColor: Color(0xFF1E3A8A),
      secondaryColor: Color(0xFFDBEAFE),
    ),
    _OnboardingContent(
      title: 'Smart Scheduling',
      description: 'Advanced calendar-based booking with instant confirmations and automated reminders.',
      icon: Icons.calendar_month_rounded,
      mainColor: Color(0xFF0F766E),
      secondaryColor: Color(0xFFCCFBF1),
    ),
    _OnboardingContent(
      title: 'Dedicated Panels',
      description: 'Isolated professional environments for every Admin, Doctor, and Consultant.',
      icon: Icons.admin_panel_settings_rounded,
      mainColor: Color(0xFF334155),
      secondaryColor: Color(0xFFF1F5F9),
    ),
  ];

  Future<void> _completeOnboarding() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    final service = ref.read(appPreferencesServiceProvider);
    await service.markOnboardingSeen();
    ref.invalidate(onboardingSeenProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              final page = _pages[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [page.secondaryColor, Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Glassmorphic Decorative Circle
                    ClipRRect(
                      borderRadius: BorderRadius.circular(120),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                            boxShadow: [
                              BoxShadow(
                                color: page.mainColor.withValues(alpha: 0.1),
                                blurRadius: 40,
                                offset: const Offset(0, 20),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              page.icon,
                              size: 100,
                              color: page.mainColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    Text(
                      page.title.toUpperCase(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: page.mainColor,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      page.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.black.withValues(alpha: 0.6),
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Bottom Navigation
          Positioned(
            bottom: 50,
            left: 40,
            right: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Page Indicator
                Row(
                  children: List.generate(
                    _pages.length,
                    (index) => Container(
                      margin: const EdgeInsets.only(right: 8),
                      height: 5,
                      width: _currentIndex == index ? 28 : 10,
                      decoration: BoxDecoration(
                        color: _currentIndex == index 
                            ? _pages[_currentIndex].mainColor 
                            : _pages[_currentIndex].mainColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                
                // Glassmorphic Action Button
                GestureDetector(
                  onTap: () {
                    if (_currentIndex < _pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeInOutCubic,
                      );
                    } else {
                      _completeOnboarding();
                    }
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        decoration: BoxDecoration(
                          color: _pages[_currentIndex].mainColor.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: _pages[_currentIndex].mainColor.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _currentIndex == _pages.length - 1 ? 'START' : 'NEXT',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Skip Button
          Positioned(
            top: 60,
            right: 20,
            child: TextButton(
              onPressed: _completeOnboarding,
              child: Text(
                'SKIP',
                style: TextStyle(
                  color: _pages[_currentIndex].mainColor.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingContent {
  const _OnboardingContent({
    required this.title,
    required this.description,
    required this.icon,
    required this.mainColor,
    required this.secondaryColor,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color mainColor;
  final Color secondaryColor;
}

