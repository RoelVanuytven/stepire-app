import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// De schatkist op de kaart: een kistje in een okeren cirkel. Een tik toont
/// in welke straat ze ligt.
class TreasureMarkerWidget extends StatelessWidget {
  const TreasureMarkerWidget({
    super.key,
    required this.streetName,
    required this.onTap,
  });

  /// Klikzone van de marker op de kaart: minstens 48 px (WCAG, vinger).
  static const double size = AppSpacing.minTapTarget;

  /// Zichtbare grootte van de kist (kleiner dan de klikzone).
  static const double visualSize = AppSpacing.xxl + AppSpacing.sm;

  /// De straat met de kist.
  final String streetName;

  /// Tik op de kist.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Schatkist in $streetName',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Container(
              width: visualSize,
              height: visualSize,
              decoration: BoxDecoration(
                color: colors.secondary,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: AppSpacing.xs),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.3),
                    blurRadius: AppSpacing.xs,
                  ),
                ],
              ),
              child: Icon(Icons.redeem, color: colors.onSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
