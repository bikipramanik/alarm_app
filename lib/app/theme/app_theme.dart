import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color backgroundColor = Color(0xFF000000);
  static const Color cardColor = Color(0xFF1E1E20);
  static const Color cardColorSecondary = Color(0xFF252528);
  static const Color primaryOrange = Color(0xFFE06A4E);
  static const Color primaryOrangeGlow = Color(0x66E06A4E);
  static const Color badgeBackground = Color(0xFF35353A);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textMuted = Color(0xFF636366);
  static const Color dividerColor = Color(0xFF2C2C2E);
  static const Color switchOffTrack = Color(0xFF2C2C2E);
  static const Color switchOffThumb = Color(0xFF48484A);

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
        iconTheme: IconThemeData(color: textPrimary),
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
