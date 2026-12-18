import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/map_config.dart';

/// Kleine legende linksboven op de spelkaart: welke lijnen van jou zijn,
/// welke van anderen en welke nog vrij. De lijnen verschillen in dikte en
/// rand, niet enkel in kleur.
class MapLegendWidget extends StatelessWidget {
  const MapLegendWidget({super.key, required this.playerColorHex});

  /// Kleur van de speler als `#RRGGBB`.
  final String playerColorHex;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Semantics(
      container: true,
      label:
          'Legende: dikke lijn met donkere rand is jouw straat, '
          'gekleurde lijn is van een andere speler, dunne grijze lijn is vrij',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(
                theme,
                'Jouw straten',
                AppColors.fromHex(playerColorHex),
                MapConfig.myStreetWidth,
                colors.onSurface,
              ),
              _row(
                theme,
                'Van anderen',
                AppColors.plum,
                MapConfig.ownedStreetWidth,
                null,
              ),
              _row(
                theme,
                'Vrij',
                colors.outline,
                MapConfig.freeStreetWidth,
                null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(
    ThemeData theme,
    String label,
    Color color,
    double width,
    Color? border,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSpacing.xl,
            height:
                width + (border == null ? 0 : 2 * MapConfig.streetBorderWidth),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(width),
              border: border == null
                  ? null
                  : Border.all(
                      color: border,
                      width: MapConfig.streetBorderWidth,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
