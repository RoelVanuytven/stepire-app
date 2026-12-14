import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// De speler op de kaart: een bolletje in zijn kleur met een witte rand.
class PlayerMarkerWidget extends StatelessWidget {
  const PlayerMarkerWidget({super.key, required this.colorHex});

  /// Kleur van de speler als `#RRGGBB`.
  final String colorHex;

  /// Breedte en hoogte van het bolletje.
  static const double size = AppSpacing.xl;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Jouw plaats',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.fromHex(colorHex),
          shape: BoxShape.circle,
          border: Border.all(color: colors.onPrimary, width: AppSpacing.xs),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.3),
              blurRadius: AppSpacing.xs,
            ),
          ],
        ),
      ),
    );
  }
}
