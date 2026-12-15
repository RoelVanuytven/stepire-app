import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/birthday_chip_widget.dart';

/// De straat waarin je nu wandelt, met een balk die toont hoeveel procent je
/// er al gewandeld hebt. Vanaf 90% krijg je 25% extra punten.
class CurrentStreetWidget extends StatelessWidget {
  const CurrentStreetWidget({
    super.key,
    required this.street,
    required this.percent,
  });

  /// De straat, of null als je niet in een straat van het spel loopt.
  final Street? street;

  /// Gewandeld deel van de straat (0–100).
  final int percent;

  @override
  Widget build(BuildContext context) {
    final Street? current = street;
    if (current == null) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    final bool full = percent >= 90;
    return Semantics(
      label: '${current.name}, $percent procent gewandeld',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.signpost_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  current.name,
                  style: theme.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                full ? '$percent% · +25%' : '$percent%',
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          if (current.birthday != null)
            Align(
              alignment: Alignment.centerLeft,
              child: BirthdayChipWidget(birthday: current.birthday!),
            ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(
            value: percent / 100,
            minHeight: AppSpacing.sm,
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            color: full ? theme.colorScheme.secondary : null,
          ),
        ],
      ),
    );
  }
}
