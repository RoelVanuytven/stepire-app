import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/app_typography.dart';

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
          primary: AppColors.terracottaDeep,
          onPrimary: Colors.white,
          secondary: AppColors.ochreDeep,
          onSecondary: Colors.white,
          tertiary: AppColors.plum,
          surface: AppColors.parchment,
          onSurface: AppColors.ink,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: AppColors.parchment,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.terracottaDeep,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      // Tabs staan in de oranje balk: alle tekst volledig wit (contrast
      // 5,3 : 1); de gekozen tab herken je aan de okeren streep en vette
      // tekst, niet enkel aan een kleur.
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white,
        labelStyle: TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w400),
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
