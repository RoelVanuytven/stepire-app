import 'package:flutter/material.dart';
import 'package:stepire_app/models/group.dart';

/// Eén groep in de lijst: naam, eigenaar, aantal leden en of je lid bent.
class GroupTileWidget extends StatelessWidget {
  const GroupTileWidget({super.key, required this.group, required this.onTap});

  /// De groep.
  final Group group;

  /// Opent de groep.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String members = group.memberCount == 1
        ? '1 lid'
        : '${group.memberCount} leden';

    return Card(
      child: ListTile(
        leading: Icon(Icons.groups_outlined, color: theme.colorScheme.primary),
        title: Text(group.name),
        subtitle: Text('van ${group.ownerName} · $members'),
        trailing: group.isMember
            ? Tooltip(
                message: group.isOwner ? 'Jouw groep' : 'Je bent lid',
                child: Icon(
                  group.isOwner ? Icons.star : Icons.check_circle,
                  color: theme.colorScheme.secondary,
                ),
              )
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
