import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Begin of einde van je route bij een bewaarde wandeling: het begin is een
/// open bolletje in de kleur van je route, het einde een vol bolletje met
/// een vlag.
class RouteEndpointWidget extends StatelessWidget {
  const RouteEndpointWidget({
    super.key,
    required this.color,
    required this.isFinish,
  });

  /// Breedte en hoogte van de markering.
  static const double size = AppSpacing.xl;

  /// Kleur van de route.
  final Color color;

  /// `true` voor het einde, `false` voor het begin.
  final bool isFinish;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      label: isFinish ? 'Einde van de wandeling' : 'Begin van de wandeling',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isFinish ? color : colors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: isFinish ? colors.surface : color,
            width: AppSpacing.xs,
          ),
        ),
        child: isFinish
            ? Icon(Icons.flag, size: AppSpacing.md, color: colors.surface)
            : null,
      ),
    );
  }
}
