import 'package:flutter/material.dart';

/// Defines the color palette for the Mini SaaS Booking App.
class AppColors {
  AppColors._();

  // Primary brand color
  static const Color primary = Color(0xFF0D9488); // Refined Teal 600
  static const Color primaryDark = Color(0xFF0F766E); // Teal 700
  static const Color primaryLight = Color(0xFFCCFBF1); // Teal 100

  // Background and surface colors
  static const Color background = Color(0xFFF8FAFC); // Slate 50
  static const Color surfaceColor = Colors.white;

  // Text colors
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 600
  static const Color textPlaceholder = Color(0xFF94A3B8); // Slate 400

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFE11D48); // Rose 600
  static const Color warning = Color(0xFFF59E0B);
  
  // Design system constants
  static const Color border = Color(0xFFE2E8F0); // Slate 200
  static const Color shadow = Color(0x0D000000); // 5% black for subtle lift
}
