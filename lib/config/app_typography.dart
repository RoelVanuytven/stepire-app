import 'package:flutter/material.dart';

/// De typescale van Stepire (les 6, UI-principes): basis 16 px, ratio ±1,25,
/// afgerond op het 4-px-raster, plus 14 px voor compacte tekst (de compacte
/// basis uit de les). Zes groottes, één lettertype (Roboto); de hiërarchie
/// komt uit grootte en gewicht.
///
/// | Rol        | Grootte | Gewicht | Regelhoogte |
/// | ---------- | ------- | ------- | ----------- |
/// | H1         | 32      | 700     | 1,25        |
/// | H2         | 24      | 700/600 | 1,25        |
/// | H3         | 20      | 600     | 1,3         |
/// | Body       | 16      | 400     | 1,5         |
/// | Compact    | 14      | 400/600 | 1,45        |
/// | Small      | 12      | 400/600 | 1,4         |
///
/// De Material-rollen (headline, title, body, label) wijzen naar deze
/// groottes; widgets gebruiken altijd `Theme.of(context).textTheme`.
class AppTypography {
  const AppTypography._();

  /// Grootte van H1.
  static const double h1 = 32;

  /// Grootte van H2.
  static const double h2 = 24;

  /// Grootte van H3.
  static const double h3 = 20;

  /// Grootte van lopende tekst.
  static const double body = 16;

  /// Grootte van compacte tekst (lijsten, knoppen).
  static const double compact = 14;

  /// Grootte van kleine tekst (bijschriften).
  static const double small = 12;

  /// Alle groottes die in de app mogen voorkomen.
  static const List<double> scale = [h1, h2, h3, body, compact, small];

  static TextStyle _style(double size, FontWeight weight, double height) =>
      TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: 0,
      );

  /// De tekststijlen van het thema.
  static TextTheme get textTheme => TextTheme(
    displayLarge: _style(h1, FontWeight.w700, 1.25),
    displayMedium: _style(h1, FontWeight.w700, 1.25),
    displaySmall: _style(h1, FontWeight.w700, 1.25),
    headlineLarge: _style(h1, FontWeight.w700, 1.25),
    headlineMedium: _style(h2, FontWeight.w700, 1.25),
    headlineSmall: _style(h2, FontWeight.w600, 1.25),
    titleLarge: _style(h3, FontWeight.w600, 1.3),
    titleMedium: _style(body, FontWeight.w600, 1.4),
    titleSmall: _style(compact, FontWeight.w600, 1.4),
    bodyLarge: _style(body, FontWeight.w400, 1.5),
    bodyMedium: _style(compact, FontWeight.w400, 1.45),
    bodySmall: _style(small, FontWeight.w400, 1.4),
    labelLarge: _style(compact, FontWeight.w600, 1.4),
    labelMedium: _style(small, FontWeight.w600, 1.4),
    labelSmall: _style(small, FontWeight.w500, 1.4),
  );
}
