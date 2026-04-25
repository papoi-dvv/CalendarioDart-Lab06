import 'package:flutter/material.dart';

enum AppThemeMode {
  light,
  dark,
  ocean,
}

class AppTheme {
  // Colores Neon
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonCyan = Color(0xFF00FFFF);
  static const Color neonPurple = Color(0xFF8338EC);
  static const Color neonPink = Color(0xFFFF006E);
  static const Color neonYellow = Color(0xFFFFBE0B);
  static const Color neonBlue = Color(0xFF0088FF);
  static const Color darkBg = Color(0xFF0B0E27);
  static const Color darkBg2 = Color(0xFF1B1F3B);

  static ThemeData getLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: neonGreen,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        foregroundColor: neonGreen,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: neonGreen,
        foregroundColor: darkBg,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: neonGreen.withOpacity(0.2),
        labelStyle: const TextStyle(color: darkBg),
        selectedColor: neonGreen,
      ),
      useMaterial3: true,
    );
  }

  static ThemeData getDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: neonPurple,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg2,
        foregroundColor: neonCyan,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: neonPink,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: neonPurple.withOpacity(0.3),
        labelStyle: const TextStyle(color: Colors.white),
        selectedColor: neonPurple,
      ),
      useMaterial3: true,
    );
  }

  static ThemeData getOceanTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: neonCyan,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg2,
        foregroundColor: neonCyan,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: neonCyan,
        foregroundColor: darkBg,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: neonCyan.withOpacity(0.3),
        labelStyle: const TextStyle(color: Colors.white),
        selectedColor: neonCyan,
      ),
      useMaterial3: true,
    );
  }

  static ThemeData getTheme(AppThemeMode themeMode) {
    switch (themeMode) {
      case AppThemeMode.light:
        return getLightTheme();
      case AppThemeMode.dark:
        return getDarkTheme();
      case AppThemeMode.ocean:
        return getOceanTheme();
    }
  }
}
