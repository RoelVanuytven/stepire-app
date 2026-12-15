import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/ranking_type.dart';

/// Filter en sortering van de rankings: het niveau (straat, deelgemeente,
/// gemeente) en waarop gesorteerd wordt (rijk of punten).
class RankingFiltersWidget extends StatelessWidget {
  const RankingFiltersWidget({
    super.key,
    required this.level,
    required this.type,
    required this.onLevelChanged,
    required this.onTypeChanged,
  });

  /// Het gekozen niveau.
  final RankingLevel level;

  /// Rijk of punten.
  final RankingType type;

  /// Een ander niveau gekozen.
  final ValueChanged<RankingLevel> onLevelChanged;

  /// Rijk of punten gekozen.
  final ValueChanged<RankingType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Vijf niveaus passen niet naast elkaar op een gsm: keuzechips.
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final RankingLevel option in RankingLevel.values)
              ChoiceChip(
                label: Text(option.label),
                selected: option == level,
                onSelected: (_) => onLevelChanged(option),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<RankingType>(
          segments: const [
            ButtonSegment(
              value: RankingType.empire,
              label: Text('Rijk'),
              icon: Icon(Icons.flag_outlined),
            ),
            ButtonSegment(
              value: RankingType.points,
              label: Text('Punten'),
              icon: Icon(Icons.emoji_events_outlined),
            ),
          ],
          selected: {type},
          onSelectionChanged: (choice) => onTypeChanged(choice.first),
        ),
      ],
    );
  }
}
