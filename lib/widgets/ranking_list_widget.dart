import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:stepire_app/widgets/ranking_podium_widget.dart';
import 'package:stepire_app/widgets/ranking_tile_widget.dart';

/// De gevulde ranking; trek naar beneden om te verversen.
class RankingListWidget extends StatelessWidget {
  const RankingListWidget({
    super.key,
    required this.entries,
    required this.onRefresh,
    this.type = RankingType.empire,
    this.onReport,
  });

  /// De lijnen van de ranking, de beste eerst.
  final List<RankingEntry> entries;

  /// Laadt de ranking opnieuw.
  final Future<void> Function() onRefresh;

  /// Waarop de ranking sorteert: dat toont het podium en elke lijn eerst.
  final RankingType type;

  /// Een spelersnaam melden (lang drukken op een lijn).
  final ValueChanged<RankingEntry>? onReport;

  /// Met minstens drie spelers staat de top 3 op een podium.
  bool get _hasPodium =>
      entries.length >= 3 &&
      entries[0].rank == 1 &&
      entries[1].rank == 2 &&
      entries[2].rank == 3;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        itemCount: _hasPodium ? entries.length - 2 : entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (!_hasPodium) {
            return RankingTileWidget(
              entry: entries[index],
              type: type,
              onReport: onReport,
            );
          }
          if (index == 0) {
            return RankingPodiumWidget(top: entries.sublist(0, 3), type: type);
          }
          return RankingTileWidget(
            entry: entries[index + 2],
            type: type,
            onReport: onReport,
          );
        },
      ),
    );
  }
}
