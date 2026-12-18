import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_type.dart';

/// Vaste balk onder de ranking met je eigen plaats, zodat je die ook ziet
/// als je lijn buiten beeld staat.
class MyRankBarWidget extends StatelessWidget {
  const MyRankBarWidget({super.key, required this.entry, required this.type});

  /// De lijn van de ingelogde speler.
  final RankingEntry entry;

  /// Waarop de ranking sorteert.
  final RankingType type;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<String> labels = entry.labelsFor(type);
    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(Icons.person_pin_circle_outlined, color: colors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Jouw plaats: ${entry.rank}',
              style: theme.textTheme.titleMedium,
            ),
            const Spacer(),
            Text(labels.first, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}
