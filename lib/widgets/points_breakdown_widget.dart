import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/points_breakdown.dart';

/// De opbouw van je punten: wandelen, volle straten, nieuwe straten en de
/// weerbonus, de groepsbonus en de schatkist. Delen zonder punten worden niet getoond
/// (behalve wandelen).
class PointsBreakdownWidget extends StatelessWidget {
  const PointsBreakdownWidget({super.key, required this.breakdown});

  /// De opbouw zoals de server ze rekende.
  final PointsBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Zo verdiende je je punten',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            _row(context, 'Wandelen (1 punt per 10 m)', breakdown.basePoints),
            if (breakdown.fullStreetPoints > 0)
              _row(
                context,
                'Volledige straten (+25%)',
                breakdown.fullStreetPoints,
              ),
            if (breakdown.discoveryPoints > 0)
              _row(context, 'Nieuwe straten (x2)', breakdown.discoveryPoints),
            if (breakdown.weatherPoints > 0)
              _row(context, 'Weerbonus (x1,5)', breakdown.weatherPoints),
            if (breakdown.groupPoints > 0)
              _row(context, 'Groepsbonus', breakdown.groupPoints),
            if (breakdown.goldenPoints > 0)
              _row(context, 'Gouden straat (x3)', breakdown.goldenPoints),
            if (breakdown.birthdayPoints > 0)
              _row(context, 'Jarige straat', breakdown.birthdayPoints),
            if (breakdown.treasurePoints > 0)
              _row(context, 'Schatkist', breakdown.treasurePoints),
            const Divider(),
            _row(context, 'Totaal', breakdown.total, isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    int points, {
    bool isTotal = false,
  }) {
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? style = isTotal ? text.titleMedium : text.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(isTotal ? '$points' : '+$points', style: style),
        ],
      ),
    );
  }
}
