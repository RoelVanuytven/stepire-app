import 'package:flutter/material.dart';

/// De huisstijlkleuren van Stepire (zie Stepire-opzet, deel 10.2).
class AppColors {
  const AppColors._();

  /// Jouw straten en knoppen.
  static const Color terracotta = Color(0xFFC4552D);

  /// Beloningen en goud.
  static const Color ochre = Color(0xFFD9A441);

  /// Tekst.
  static const Color ink = Color(0xFF23302A);

  /// Achtergrond.
  static const Color parchment = Color(0xFFF2ECE1);

  /// Tegenstanders.
  static const Color sage = Color(0xFF8FA58C);

  /// Tegenstanders en verenigingen.
  static const Color plum = Color(0xFF8A6A88);

  /// Petrol: extra spelerskleur.
  static const Color petrol = Color(0xFF3E7C74);

  /// Framboos: extra spelerskleur.
  static const Color raspberry = Color(0xFFB5446E);

  /// Leisteen: extra spelerskleur.
  static const Color slate = Color(0xFF5B6C9E);

  /// Kastanje: extra spelerskleur.
  static const Color chestnut = Color(0xFF7A5C3E);

  /// De kleuren waaruit een speler kan kiezen voor zijn straten op de kaart.
  /// Allemaal donker genoeg om leesbaar te zijn op de lichte achtergrond.
  static const List<Color> playerColors = [
    terracotta,
    ochre,
    sage,
    plum,
    petrol,
    raspberry,
    slate,
    chestnut,
  ];

  /// Zet `#RRGGBB` (zoals de backend het bewaart) om naar een [Color].
  /// Bij een onleesbare waarde krijg je [terracotta].
  static Color fromHex(String hex) {
    final String digits = hex.replaceFirst('#', '');
    final int? value = digits.length == 6
        ? int.tryParse(digits, radix: 16)
        : null;
    return value == null ? terracotta : Color(0xFF000000 | value);
  }

  /// Zet een [Color] om naar `#RRGGBB` voor de backend.
  static String toHex(Color color) {
    final int rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
