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

  // Donkere tinten (toegankelijkheid, WCAG AA). De huisstijlkleuren hierboven
  // blijven de primitives; in schermen en op de kaart gebruiken we deze tinten
  // waar tekst of iconen op of naast een lichte achtergrond staan.

  /// Terracotta voor knoppen, titelbalk en tekst: wit erop 5,3 : 1, zelf op
  /// perkament 4,5 : 1 (de huisstijlkleur haalt 4,48 en 3,8).
  static const Color terracottaDeep = Color(0xFFB14D29);

  /// Oker voor iconen, lijnen en spelers: 3,9 : 1 op perkament, wit erop
  /// 4,6 : 1 (de huisstijlkleur haalt 1,9).
  static const Color ochreDeep = Color(0xFF986E1E);

  /// Salie voor lijnen en spelers: 3,8 : 1 op perkament, wit erop 4,5 : 1
  /// (de huisstijlkleur haalt 2,3).
  static const Color sageDeep = Color(0xFF657D62);

  /// Oude spelerskleuren (nog zo bewaard op de server) en hun leesbare tint.
  static const Map<int, Color> _accessible = {
    0xC4552D: terracottaDeep,
    0xD9A441: ochreDeep,
    0x8FA58C: sageDeep,
  };

  /// De kleuren waaruit een speler kan kiezen voor zijn straten op de kaart.
  /// Elke kleur haalt 3 : 1 als lijn op perkament en 4,5 : 1 met witte tekst
  /// erop (de letter in het rondje).
  static const List<Color> playerColors = [
    terracottaDeep,
    ochreDeep,
    sageDeep,
    plum,
    petrol,
    raspberry,
    slate,
    chestnut,
  ];

  /// Zet `#RRGGBB` (zoals de backend het bewaart) om naar een [Color].
  /// Bij een onleesbare waarde krijg je [terracottaDeep]. De oude, te lichte
  /// huisstijlkleuren worden hun leesbare tint.
  static Color fromHex(String hex) {
    final String digits = hex.replaceFirst('#', '');
    final int? value = digits.length == 6
        ? int.tryParse(digits, radix: 16)
        : null;
    if (value == null) return terracottaDeep;
    return _accessible[value] ?? Color(0xFF000000 | value);
  }

  /// Zet een [Color] om naar `#RRGGBB` voor de backend.
  static String toHex(Color color) {
    final int rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
