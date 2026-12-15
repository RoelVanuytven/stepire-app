import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Bronvermelding linksonder op de kaart. De straten komen uit
/// OpenStreetMap; de licentie (ODbL) vraagt dat we dat zichtbaar vermelden.
class MapAttributionWidget extends StatelessWidget {
  const MapAttributionWidget({super.key, this.extra});

  /// Een tweede bron (bv. het radarbeeld), of null.
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Align(
      alignment: Alignment.bottomLeft,
      child: ColoredBox(
        color: theme.colorScheme.surface.withValues(alpha: 0.8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            extra == null
                ? '© OpenStreetMap-bijdragers'
                : '© OpenStreetMap-bijdragers · $extra',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ),
    );
  }
}
