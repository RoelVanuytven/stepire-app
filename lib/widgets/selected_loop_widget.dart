import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/planned_loop.dart';

/// Kaartje onderaan de kaart met de gekozen lus: lengte, verwachte punten,
/// starten of weghalen.
class SelectedLoopWidget extends StatelessWidget {
  const SelectedLoopWidget({
    super.key,
    required this.loop,
    required this.onStart,
    required this.onClear,
  });

  /// De gekozen lus.
  final PlannedLoop loop;

  /// Start de wandeling met deze lus.
  final VoidCallback onStart;

  /// Haalt de lus van de kaart.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.route, color: theme.colorScheme.secondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Lus van ${Formatters.distance(loop.lengthMeters)} · '
                '±${loop.expectedPoints} punten',
                style: theme.textTheme.titleSmall,
              ),
            ),
            IconButton(
              tooltip: 'Lus weghalen',
              icon: const Icon(Icons.close),
              onPressed: onClear,
            ),
            FilledButton(
              // Het thema maakt knoppen even breed als het scherm; hier niet.
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSpacing.minTapTarget),
              ),
              onPressed: onStart,
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}
