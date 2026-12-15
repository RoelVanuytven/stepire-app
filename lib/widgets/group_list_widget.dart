import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/widgets/group_tile_widget.dart';

/// De gevulde groepenlijst; trek naar beneden om te verversen.
class GroupListWidget extends StatelessWidget {
  const GroupListWidget({
    super.key,
    required this.groups,
    required this.onTap,
    required this.onRefresh,
  });

  /// De groepen.
  final List<Group> groups;

  /// Opent een groep.
  final ValueChanged<Group> onTap;

  /// Laadt de lijst opnieuw.
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        // Ruimte onderaan, zodat de knop "Groep maken" niets bedekt.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl * 3,
        ),
        itemCount: groups.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => GroupTileWidget(
          group: groups[index],
          onTap: () => onTap(groups[index]),
        ),
      ),
    );
  }
}
