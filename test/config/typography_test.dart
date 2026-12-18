import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/config/app_typography.dart';

void main() {
  test('elke tekststijl gebruikt een grootte uit de typescale', () {
    final TextTheme text = AppTheme.light().textTheme;
    final List<TextStyle?> styles = [
      text.displayLarge,
      text.displayMedium,
      text.displaySmall,
      text.headlineLarge,
      text.headlineMedium,
      text.headlineSmall,
      text.titleLarge,
      text.titleMedium,
      text.titleSmall,
      text.bodyLarge,
      text.bodyMedium,
      text.bodySmall,
      text.labelLarge,
      text.labelMedium,
      text.labelSmall,
    ];
    for (final TextStyle? style in styles) {
      expect(AppTypography.scale, contains(style!.fontSize));
      expect(style.color, isNotNull, reason: 'kleur uit het thema');
    }
  });

  test('lopende tekst heeft regelhoogte 1,4–1,6', () {
    final TextTheme text = AppTheme.light().textTheme;
    expect(text.bodyLarge!.height, inInclusiveRange(1.4, 1.6));
    expect(text.bodyMedium!.height, inInclusiveRange(1.4, 1.6));
  });
}
