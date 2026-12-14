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
      subtitle: street.conquered ? const Text('Veroverd!') : null,
      trailing: Text('+${street.points}', style: theme.textTheme.titleMedium),
    );
  }
}
