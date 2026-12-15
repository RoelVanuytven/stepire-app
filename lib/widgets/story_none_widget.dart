import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Nog geen verhaal: vraag de speler of hij weet naar wie of wat de straat
/// genoemd is. Zelf voorstellen in Stepire, of OpenStreetMap aanvullen via
/// MapComplete.
class StoryNoneWidget extends StatelessWidget {
  const StoryNoneWidget({
    super.key,
    required this.streetName,
    required this.onSuggest,
    required this.onOpenMapComplete,
  });

  /// Naam van de straat.
  final String streetName;

  /// Opent het formulier voor een voorstel.
  final VoidCallback onSuggest;

  /// Opent MapComplete (thema etymologie) op deze straat.
  final VoidCallback onOpenMapComplete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.history_edu,
          size: AppSpacing.xxl,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Nog geen verhaal voor de $streetName.',
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Weet jij naar wie of wat ze genoemd is?',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton.icon(
          onPressed: onSuggest,
          icon: const Icon(Icons.edit_note),
          label: const Text('Stel het voor'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: onOpenMapComplete,
          icon: const Icon(Icons.open_in_new),
          label: const Text('Aanvullen op MapComplete'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'MapComplete vult OpenStreetMap aan (eigen OSM-account nodig). Stepire '
          'neemt het de dag erna vanzelf over.',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
