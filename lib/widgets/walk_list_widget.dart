import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/widgets/walk_tile_widget.dart';

/// De gevulde lijst met wandelingen; trek naar beneden om te verversen.
class WalkListWidget extends StatelessWidget {
  const WalkListWidget({
    super.key,
    required this.walks,
    required this.onTap,
    required this.onRefresh,
  });

  /// De wandelingen.
  final List<Walk> walks;

  /// Opent een wandeling.
  final ValueChanged<Walk> onTap;

  /// Laadt de lijst opnieuw.
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        // Ruimte onderaan, zodat de knop "Wandeling starten" niets bedekt.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl * 3,
        ),
        itemCount: walks.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => WalkTileWidget(
          walk: walks[index],
          onTap: () => onTap(walks[index]),
        ),
      ),
    );
  }
}
