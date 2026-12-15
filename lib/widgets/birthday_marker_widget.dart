import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Een taart op de kaart bij een straat die vandaag jarig is.
class BirthdayMarkerWidget extends StatelessWidget {
  const BirthdayMarkerWidget({
    super.key,
    required this.streetName,
    required this.onTap,
  });

  /// Grootte van de marker op de kaart.
  static const double size = AppSpacing.xxl;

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
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: colors.surface, width: AppSpacing.xs),
          ),
          child: Icon(Icons.cake, color: colors.onPrimary, size: AppSpacing.lg),
        ),
      ),
    );
  }
}
