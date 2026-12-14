import 'package:flutter/material.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/walk.dart';

/// Eén wandeling in de lijst: naam, wanneer, hoe ver en hoeveel punten.
class WalkTileWidget extends StatelessWidget {
  const WalkTileWidget({super.key, required this.walk, required this.onTap});

  /// De wandeling.
  final Walk walk;

  /// Opent de wandeling.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String details = [
      Formatters.dateTime(walk.startedAt),
      Formatters.distance(walk.distanceMeters),
      Formatters.duration(walk.duration),
    ].join(' · ');

    return Card(
      child: ListTile(
        leading: Icon(Icons.directions_walk, color: theme.colorScheme.primary),
        title: Text(walk.name),
        subtitle: Text(details),
        trailing: walk.isPending
            ? const Tooltip(
                message: 'Punten worden nog berekend',
                child: Icon(Icons.hourglass_top),
              )
            : Text('${walk.points} p', style: theme.textTheme.titleMedium),
        onTap: onTap,
      ),
    );
  }
}
