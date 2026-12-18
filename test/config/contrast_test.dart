import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/app_theme.dart';

/// Contrast volgens WCAG 2.2.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _ratio(Color a, Color b) {
  final double x = _luminance(a);
  final double y = _luminance(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  final ColorScheme colors = AppTheme.light().colorScheme;
  const Color white = Colors.white;
  const Color parchment = AppColors.parchment;

  group('WCAG AA in het thema', () {
    test('tekst haalt 4,5 : 1', () {
      expect(_ratio(colors.onPrimary, colors.primary), greaterThan(4.5));
      expect(_ratio(colors.primary, white), greaterThan(4.5));
      expect(_ratio(colors.primary, parchment), greaterThanOrEqualTo(4.5));
      expect(_ratio(colors.onSurface, parchment), greaterThan(4.5));
      expect(_ratio(colors.onSurfaceVariant, white), greaterThan(4.5));
      expect(_ratio(colors.error, white), greaterThan(4.5));
      expect(_ratio(colors.onSecondary, colors.secondary), greaterThan(4.5));
    });

    test('iconen en randen halen 3 : 1', () {
      expect(_ratio(colors.secondary, white), greaterThan(3));
      expect(_ratio(colors.secondary, parchment), greaterThan(3));
      expect(_ratio(colors.outline, white), greaterThan(3));
    });

    test('elke spelerskleur: lijn 3 : 1 op perkament, wit erop 4,5 : 1', () {
      for (final Color color in AppColors.playerColors) {
        final String hex = AppColors.toHex(color);
        expect(_ratio(color, parchment), greaterThan(3), reason: hex);
        expect(_ratio(white, color), greaterThanOrEqualTo(4.5), reason: hex);
      }
    });

    test('oude, te lichte kleuren van de server worden leesbaar', () {
      expect(AppColors.fromHex('#D9A441'), AppColors.ochreDeep);
      expect(AppColors.fromHex('#8FA58C'), AppColors.sageDeep);
      expect(AppColors.fromHex('#C4552D'), AppColors.terracottaDeep);
      expect(AppColors.fromHex('#3E7C74'), AppColors.petrol);
    });
  });
}
