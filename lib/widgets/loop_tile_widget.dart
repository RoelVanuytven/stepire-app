import 'package:flutter/material.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/planned_loop.dart';

/// Eén voorgestelde lus: lengte, verwachte punten en hoeveel nieuwe en te
/// veroveren straten erin liggen.
class LoopTileWidget extends StatelessWidget {
  const LoopTileWidget({super.key, required this.loop, required this.onTap});

  /// De lus.
  final PlannedLoop loop;

  /// Kiest de lus.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(Icons.route, color: theme.colorScheme.secondary),
        title: Text(
          '${Formatters.distance(loop.lengthMeters)} · ±${loop.expectedPoints} punten',
        ),
        subtitle: Text(
          '${loop.newStreets} nieuwe straten · ${loop.conquerableStreets} te '
          'veroveren\n${loop.streetNames.take(4).join(', ')}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
