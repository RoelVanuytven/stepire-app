import 'package:flutter/material.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/planned_loop.dart';

/// Eén voorgestelde lus: lengte, verwachte punten en hoeveel nieuwe en te
/// veroveren straten erin liggen. Haalt de lus het puntendoel niet, dan
/// staat erbij hoeveel punten er ontbreken.
class LoopTileWidget extends StatelessWidget {
  const LoopTileWidget({
    super.key,
    required this.loop,
    required this.onTap,
    this.shortBy,
  });

  /// De lus.
  final PlannedLoop loop;

  /// Zoveel punten te weinig voor het doel, of null.
  final int? shortBy;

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
          '${Formatters.distance(loop.lengthMeters)} · ±${loop.expectedPoints} punten'
          '${shortBy == null ? '' : ' · $shortBy te weinig'}',
        ),
        subtitle: Text(
          '${loop.newStreets} nieuwe straten (x2) · ${loop.conquerableStreets} '
          'te veroveren\n${loop.streetNames.take(4).join(', ')}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
