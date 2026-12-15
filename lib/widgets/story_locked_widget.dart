import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street_story.dart';

/// Er is een verhaal, maar het zit nog op slot: wandel de straat eerst.
class StoryLockedWidget extends StatelessWidget {
  const StoryLockedWidget({super.key, required this.story});

  /// Het verhaal (enkel de titel is bekend).
  final StreetStory story;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.lock_outline,
          size: AppSpacing.xxl,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Genoemd naar ${story.title ?? 'iemand'}',
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Wandel door de ${story.streetName} om haar verhaal te lezen.',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
