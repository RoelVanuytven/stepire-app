import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';

/// Het thema van de app: één plaats voor kleuren, knoppen en balken.
///
/// Widgets halen hun kleuren uit `Theme.of(context).colorScheme` en hun
/// tekststijlen uit `Theme.of(context).textTheme`, nooit uit vaste waarden.
class AppTheme {
  const AppTheme._();

  /// Het lichte thema in de Stepire-huisstijl.
  static ThemeData light() {
    final ColorScheme colorScheme =
        ColorScheme.fromSeed(seedColor: AppColors.terracotta).copyWith(
          primary: AppColors.terracotta,
          onPrimary: Colors.white,
          secondary: AppColors.ochre,
          onSecondary: AppColors.ink,
          tertiary: AppColors.plum,
          surface: AppColors.parchment,
          onSurface: AppColors.ink,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.parchment,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.terracotta,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      // Tabs staan in de oranje balk: wit, de gekozen tab met een okeren
      // streep (zoals de gekozen tab in de navigatiebalk).
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withValues(alpha: 0.8),
        indicatorColor: AppColors.ochre,
        dividerColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 1,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.ochre.withValues(alpha: 0.35),
      ),
    );
  }
}
