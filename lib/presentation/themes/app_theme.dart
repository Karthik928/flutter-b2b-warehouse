import 'package:flutter/material.dart';

class AppTheme {
  // App theme color - b2b Seals orange
  static const Color primaryColor = Color(0xFFFE9F43);

  static ThemeData light() {
    final base = ThemeData.light();
    final colorScheme = ColorScheme.fromSeed(seedColor: primaryColor);
    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.grey[50],
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: base.textTheme
          .apply(bodyColor: Colors.black87, displayColor: Colors.black87)
          .copyWith(
            titleLarge: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            bodyLarge: const TextStyle(fontSize: 16),
            bodyMedium: const TextStyle(fontSize: 14),
          ),
      // cardTheme: CardTheme(
      //   elevation: 2,
      //   margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        minLeadingWidth: 40,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withValues(alpha: 0.6),
        elevation: 8,
      ),
    );
  }
}

