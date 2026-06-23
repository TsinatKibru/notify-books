import 'package:flutter/material.dart';

class AppTheme {
  // Color Tokens
  static const Color colorPrimary = Color(0xFF1EC88E);
  static const Color colorPrimaryDark = Color(0xFF169B6E);
  static const Color colorDebit = Color(0xFFFF5C5C);
  static const Color colorSurface = Color(0xFFF5F7FA);
  static const Color colorCard = Color(0xFFFFFFFF);

  // ── CHANGED: drop the blue-slate entirely, use a clean off-white header ──
static const Color colorHeader = Color(0xFFE6F4F0);

  // ── CHANGED: header text/icons must flip to dark since bg is now light ──
  static const Color colorHeaderText = Color(0xFF1F2937);
  static const Color colorHeaderIcon = Color(0xFF374151);

  static const Color textPrimary = Color(0xFF374151);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color dividerColor = Color(0xFFE5E7EB);

  static const Color creditBackground = Color(0xFFD1FAE5);
  static const Color debitBackground = Color(0xFFFFE4E4);

  // Border Radius
  static const double radiusTile = 14.0;
  static const double radiusCard = 20.0;
  static const double radiusChip = 20.0;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: colorPrimary,
        secondary: colorPrimary,
        surface: colorSurface,
        // ignore: deprecated_member_use
        background: colorSurface,
        error: colorDebit,
      ),
      scaffoldBackgroundColor: colorHeader,
      appBarTheme: const AppBarTheme(
        backgroundColor: colorHeader,
        elevation: 0,
        // ── icons and title now dark since header is light ──
        iconTheme: IconThemeData(color: colorHeaderIcon),
        titleTextStyle: TextStyle(
          color: colorHeaderText,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusTile),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: colorPrimary,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorCard,
        selectedColor: colorPrimary,
        labelStyle: const TextStyle(fontSize: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusChip),
          side: const BorderSide(color: dividerColor, width: 0.5),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          color: colorHeaderText, // ── was Colors.white ──
        ),
        displayMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: colorHeaderText, // ── was Colors.white ──
        ),
        bodyLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textPrimary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: textSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          color: textSecondary,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: colorCard,
        selectedItemColor: colorPrimary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}