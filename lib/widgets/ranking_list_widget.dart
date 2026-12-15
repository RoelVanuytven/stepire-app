import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/widgets/ranking_tile_widget.dart';

/// De gevulde ranking; trek naar beneden om te verversen.
class RankingListWidget extends StatelessWidget {
  const RankingListWidget({
    super.key,
    required this.entries,
    required this.onRefresh,
  });

  /// De lijnen van de ranking, de beste eerst.
  final List<RankingEntry> entries;

  /// Laadt de ranking opnieuw.
  final Future<void> Function() onRefresh;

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
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) =>
            RankingTileWidget(entry: entries[index]),
      ),
    );
  }
}
