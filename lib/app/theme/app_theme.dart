import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color backgroundColor = Color(0xFF0B0E14);
  static const Color cardColor = Color(0xFF141822);
  static const Color cardColorSecondary = Color(0xFF1C2230);
  static const Color primaryOrange = Color(0xFFFF6B35);
  static const Color primaryOrangeGlow = Color(0x33FF6B35);
  static const Color accentIndigo = Color(0xFF6366F1);
  static const Color badgeBackground = Color(0xFF222938);
  static const Color textPrimary = Color(0xFFFAFAFA);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color dividerColor = Color(0xFF1F2430);
  static const Color activeGreen = Color(0xFF10B981);
  static const Color activeGreenGlow = Color(0x3310B981);
  static const Color switchOffTrack = Color(0xFF1F2430);
  static const Color switchOffThumb = Color(0xFF4B5563);

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryOrange,
        surface: cardColor,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: backgroundColor,
        selectedItemColor: primaryOrange,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}

