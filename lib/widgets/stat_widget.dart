import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Eén cijfer met icoon en uitleg, bv. '12,4 km – Jouw rijk'. Herbruikbaar in
/// het profiel en later in de rankings en bij het resultaat van een wandeling.
class StatWidget extends StatelessWidget {
  const StatWidget({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  /// Icoon boven het cijfer.
  final IconData icon;

  /// Het cijfer zelf, al opgemaakt (bv. '12,4 km').
  final String value;

  /// Wat het cijfer betekent.
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: theme.textTheme.titleMedium),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
