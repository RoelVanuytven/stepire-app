import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Het woordmerk van Stepire met de slogan eronder.
class BrandHeaderWidget extends StatelessWidget {
  const BrandHeaderWidget({super.key, this.logoHeight = 96});

  /// Hoogte van het logo.
  final double logoHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'assets/logo/stepire-wordmark.png',
          height: logoHeight,
          semanticLabel: 'Stepire',
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Wandel. Verover. Regeer.',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
