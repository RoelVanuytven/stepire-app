import 'package:flutter/material.dart';
import 'package:stepire_app/models/walk_street.dart';

/// Eén straat in het resultaat van een wandeling. Een veroverde straat krijgt
/// een vlag en het woord "Veroverd", niet enkel een kleur.
class StreetResultTileWidget extends StatelessWidget {
  const StreetResultTileWidget({super.key, required this.street});

  /// De straat.
  final WalkStreet street;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        street.conquered ? Icons.flag : Icons.outlined_flag,
        color: street.conquered
            ? theme.colorScheme.primary
            : theme.colorScheme.outline,
      ),
      title: Text(street.name),
      subtitle: _subtitle(),
      trailing: Text('+${street.points}', style: theme.textTheme.titleMedium),
    );
  }

  /// "Veroverd! · 100% gewandeld", "35% gewandeld" of niets.
  Widget? _subtitle() {
    final int? percent = street.coveragePercent;
    final List<String> parts = [
      if (street.conquered) 'Veroverd!',
      if (percent != null) '$percent% gewandeld',
    ];
    return parts.isEmpty ? null : Text(parts.join(' · '));
  }
}
