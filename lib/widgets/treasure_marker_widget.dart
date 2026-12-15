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

  /// Grootte van de marker op de kaart.
  static const double size = AppSpacing.xxl + AppSpacing.sm;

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
        child: Container(
          width: size,
          height: size,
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
    );
  }
}
