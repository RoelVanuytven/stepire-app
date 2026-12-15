import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/shield_status.dart';

/// Je schild in het profiel: heb je er een, of hoeveel actieve dagen nog?
/// Met een korte uitleg van de 1%-regel.
class ShieldCardWidget extends StatelessWidget {
  const ShieldCardWidget({super.key, required this.shield});

  /// Je schild en actieve dagen.
  final ShieldStatus shield;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String title = shield.active
        ? 'Je hebt een schild'
        : 'Nog ${shield.daysToShield} actieve '
              '${shield.daysToShield == 1 ? 'dag' : 'dagen'} tot een schild';
    final int done = 7 - shield.daysToShield;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  shield.active ? Icons.shield : Icons.shield_outlined,
                  color: colors.secondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            if (!shield.active) ...[
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: done / 7,
                minHeight: AppSpacing.sm,
                color: colors.secondary,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${shield.activeStreakDays} actieve '
              '${shield.activeStreakDays == 1 ? 'dag' : 'dagen'} op rij. '
              'Wandel elke dag 500 m: wie een dag overslaat, verliest 1% van '
              'zijn punten per straat. Een schild vangt één dag op.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
