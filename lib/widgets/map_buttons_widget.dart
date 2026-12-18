import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// De knoppen linksonder op de kaart: "Plan een lus" en "Start wandeling".
///
/// Is er al een lus gekozen, dan staat die lus met haar eigen startknop op
/// de kaart en verdwijnt "Plan een lus" (anders liggen ze over elkaar).
class MapButtonsWidget extends StatelessWidget {
  const MapButtonsWidget({
    super.key,
    required this.showPlanLoop,
    required this.onPlanLoop,
    required this.onStartWalk,
  });

  /// `true` zolang er geen lus gekozen is.
  final bool showPlanLoop;

  /// Opent de lusplanner.
  final VoidCallback onPlanLoop;

  /// Start een wandeling (met de gekozen lus, als die er is).
  final VoidCallback onStartWalk;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPlanLoop) ...[
          FloatingActionButton.extended(
            heroTag: null,
            onPressed: onPlanLoop,
            backgroundColor: colors.surface,
            foregroundColor: colors.primary,
            icon: const Icon(Icons.route),
            label: const Text('Plan een lus'),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        // De hoofdactie van het scherm: als enige gevuld in de hoofdkleur.
        FloatingActionButton.extended(
          heroTag: null,
          onPressed: onStartWalk,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          icon: const Icon(Icons.directions_walk),
          label: const Text('Start wandeling'),
        ),
      ],
    );
  }
}
