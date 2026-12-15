import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street_story.dart';
import 'package:stepire_app/widgets/story_dates_widget.dart';

/// Het volledige straatverhaal: naar wie of wat de straat genoemd is, de
/// tekst, de jarige dagen en de bron.
class StoryUnlockedWidget extends StatelessWidget {
  const StoryUnlockedWidget({
    super.key,
    required this.story,
    required this.onOpenLink,
  });

  /// Het verhaal.
  final StreetStory story;

  /// Opent een link (Wikipedia of MapComplete).
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? wikipedia = story.wikipediaUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Genoemd naar', style: theme.textTheme.labelLarge),
        Text(story.title ?? '', style: theme.textTheme.headlineSmall),
        if (story.description != null)
          Text(story.description!, style: theme.textTheme.titleMedium),
        if (story.text != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(story.text!, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: AppSpacing.lg),
        StoryDatesWidget(dates: story.dates),
        const SizedBox(height: AppSpacing.lg),
        Text(
          story.isFromPlayer
              ? 'Bron: voorstel van een speler, goedgekeurd door Stepire.'
              : 'Bron: OpenStreetMap, Wikidata en Wikipedia (CC BY-SA 4.0).',
          style: theme.textTheme.bodySmall,
        ),
        if (wikipedia != null)
          TextButton.icon(
            onPressed: () => onOpenLink(wikipedia),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Lees meer op Wikipedia'),
          ),
        TextButton.icon(
          onPressed: () => onOpenLink(story.suggestUrl),
          icon: const Icon(Icons.edit_location_alt_outlined),
          label: const Text('Klopt er iets niet? Pas het aan op MapComplete'),
        ),
      ],
    );
  }
}
