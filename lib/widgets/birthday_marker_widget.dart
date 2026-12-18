import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Een taart op de kaart bij een straat die vandaag jarig is.
class BirthdayMarkerWidget extends StatelessWidget {
  const BirthdayMarkerWidget({
    super.key,
    required this.streetName,
    required this.onTap,
  });

  /// Klikzone van de marker op de kaart: minstens 48 px (WCAG, vinger).
  static const double size = AppSpacing.minTapTarget;

  /// Zichtbare grootte van de taart (kleiner dan de klikzone).
  static const double visualSize = AppSpacing.xxl;

  /// De jarige straat.
  final String streetName;

  /// Tik op de taart.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '$streetName is vandaag jarig',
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
                color: colors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: AppSpacing.xs),
              ),
              child: Icon(
                Icons.cake,
                color: colors.onPrimary,
                size: AppSpacing.lg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
