import 'package:flutter/material.dart';

/// The SyncRide palette from the Figma file. Screens use these names instead
/// of their own colour values.
class AppColors {
  // Brand
  static const Color primary = Color(0xFF1B4F9C);
  static const Color primaryDark = Color(0xFF123A75);
  static const Color primaryTint = Color(0xFFE8F0FB);
  static const Color teal = Color(0xFF0F9A92);
  static const Color aqua = Color(0xFF2BC8C0);

  // Surfaces
  static const Color background = Color(0xFFF4F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color track = Color(0xFFEEF2F3);
  static const Color divider = Color(0xFFD6E6EA);
  static const Color night = Color(0xFF0E1B26);
  static const Color nightSurface = Color(0xFF15263A);

  // Text
  static const Color textPrimary = Color(0xFF13293D);
  static const Color textSecondary = Color(0xFF4A6072);
  static const Color textMuted = Color(0xFF9AA8B4);

  // Status: strong colour, text on its tint, tint
  static const Color success = Color(0xFF1FA866);
  static const Color successText = Color(0xFF1E7F4F);
  static const Color successTint = Color(0xFFDDF3E6);
  static const Color warning = Color(0xFFE0A21B);
  static const Color warningText = Color(0xFF8A5A00);
  static const Color warningTint = Color(0xFFFCEFCF);
  static const Color danger = Color(0xFFC0392B);
  static const Color dangerText = Color(0xFFA8322D);
  static const Color dangerTint = Color(0xFFF8DEDC);

  /// Splash, ticket and highlight cards.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, teal, aqua],
  );
}
