import 'package:flutter/material.dart' hide Badge;
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/badge.dart';
import 'package:stepire_app/viewmodels/badges_view_model.dart';

/// Kaart "Badges" in het profiel: elke badge met een icoon, behaald in de
/// accentkleur, anders grijs met je vordering.
class BadgesCardWidget extends StatelessWidget {
  const BadgesCardWidget({super.key, required this.viewModel});

  /// Je badges.
  final BadgesViewModel viewModel;

  /// Een icoon per badge.
  static IconData iconFor(String badgeId) => switch (badgeId) {
    'ONTDEKKER' => Icons.explore,
    'VEROVERAAR' => Icons.flag,
    'STRAATKENNER' => Icons.signpost,
    'TROUW' => Icons.local_fire_department,
    'REGENRIDDER' => Icons.water_drop,
    'IJSBEER' => Icons.ac_unit,
    'PLOEGSPELER' => Icons.groups,
    'SCHATZOEKER' => Icons.redeem,
    'GOUDZOEKER' => Icons.star,
    _ => Icons.military_tech,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                viewModel.badges.isEmpty
                    ? 'Badges'
                    : 'Badges (${viewModel.earnedCount} van '
                          '${viewModel.badges.length})',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._content(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (viewModel.isLoading) return const [LinearProgressIndicator()];
    if (viewModel.errorMessage != null) {
      return [
        Text(
          viewModel.errorMessage!,
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ];
    }
    if (viewModel.badges.isEmpty) {
      return [Text('Nog geen badges.', style: theme.textTheme.bodyMedium)];
    }
    return [for (final Badge badge in viewModel.badges) _tile(context, badge)];
  }

  Widget _tile(BuildContext context, Badge badge) {
    final ThemeData theme = Theme.of(context);
    final Color color = badge.isEarned
        ? theme.colorScheme.secondary
        : theme.colorScheme.outline;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(iconFor(badge.badgeId), color: color),
      title: Text(badge.name),
      subtitle: Text(badge.description),
      trailing: badge.isEarned
          ? Icon(Icons.check_circle, color: color)
          : Text('${badge.progress}/${badge.target}'),
    );
  }
}
