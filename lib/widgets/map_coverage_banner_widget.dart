import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Smalle melding bovenaan de kaart als een deel van de buurt nog ingeladen
/// wordt (sinds 0.17.0, heel België): de straten verschijnen vanzelf, en een
/// wandeling telt mee zodra de kaart er is.
class MapCoverageBannerWidget extends StatelessWidget {
  const MapCoverageBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hourglass_top,
              size: AppSpacing.lg,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                'Een deel van de kaart wordt nog ingeladen. Je punten volgen.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
