import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/widgets/stat_widget.dart';

/// Kaart bovenaan een groep: naam, uitleg, eigenaar en aantal leden.
class GroupHeaderWidget extends StatelessWidget {
  const GroupHeaderWidget({super.key, required this.group});

  /// De groep.
  final Group group;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? description = group.description;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group.name, style: theme.textTheme.titleLarge),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(description, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: StatWidget(
                    icon: Icons.star_outline,
                    value: group.ownerName,
                    label: 'eigenaar',
                  ),
                ),
                Expanded(
                  child: StatWidget(
                    icon: Icons.groups_outlined,
                    value: '${group.memberCount}',
                    label: group.memberCount == 1 ? 'lid' : 'leden',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
