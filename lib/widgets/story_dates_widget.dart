import 'package:flutter/material.dart';
import 'package:stepire_app/models/story_date.dart';

/// De dagen waarop een straat jarig is, met wat ze dan oplevert.
class StoryDatesWidget extends StatelessWidget {
  const StoryDatesWidget({super.key, required this.dates});

  /// De dagen.
  final List<StoryDate> dates;

  static IconData _icon(String kind) => switch (kind) {
    'GEBOORTE' => Icons.cake_outlined,
    'STERFDAG' => Icons.local_florist_outlined,
    'FEESTDAG' => Icons.church_outlined,
    _ => Icons.event_outlined,
  };

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Jarige dagen', style: theme.textTheme.titleMedium),
        for (final StoryDate date in dates)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(_icon(date.kind), color: theme.colorScheme.primary),
            title: Text(date.label),
            subtitle: const Text(
              'Die dag telt de straat x3 (x5 bij 100, 150, 200 … jaar)',
            ),
          ),
      ],
    );
  }
}
