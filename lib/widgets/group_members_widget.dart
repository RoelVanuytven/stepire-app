import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group_member.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';

/// De leden van een groep, eigenaar eerst, elk met zijn kleur.
class GroupMembersWidget extends StatelessWidget {
  const GroupMembersWidget({super.key, required this.members});

  /// De leden.
  final List<GroupMember> members;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Leden', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final GroupMember member in members)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PlayerAvatarWidget(
              playerName: member.playerName,
              colorHex: member.color,
              radius: AppSpacing.lg + AppSpacing.xs,
            ),
            title: Text(member.playerName),
            subtitle: member.isOwner ? const Text('eigenaar') : null,
          ),
      ],
    );
  }
}
