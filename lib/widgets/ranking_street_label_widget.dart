import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street.dart';

/// De straat van een ranking, of een uitleg hoe je er een kiest (via de
/// kaart).
class RankingStreetLabelWidget extends StatelessWidget {
  const RankingStreetLabelWidget({super.key, required this.street});

  /// De straat, of `null` als er nog geen gekozen is.
  final Street? street;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Street? current = street;
    return Row(
      children: [
        Icon(Icons.signpost_outlined, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            current == null
                ? 'Tik op de kaart op een straat en kies "Ranking".'
                : current.name,
            style: current == null
                ? theme.textTheme.bodyMedium
                : theme.textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}
