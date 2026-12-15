import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group_walk.dart';
import 'package:stepire_app/models/group_walk_participant.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';

/// Wie wandelt mee, en wie is al aanwezig (15 minuten samen binnen 40 m).
/// Onderaan de groepsbonus die dat nu oplevert.
class GroupWalkParticipantsWidget extends StatelessWidget {
  const GroupWalkParticipantsWidget({super.key, required this.walk});

  /// De groepswandeling.
  final GroupWalk walk;

  /// De groepsbonus bij zoveel aanwezigen, als tekst.
  static String bonusLabel(int present) {
    if (present >= 4) return 'x1,5';
    if (present == 3) return 'x1,35';
    if (present == 2) return 'x1,2';
    return 'nog geen';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Wandelen mee (${walk.participants.length})',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final GroupWalkParticipant person in walk.participants)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PlayerAvatarWidget(
              playerName: person.playerName,
              colorHex: person.color,
              radius: AppSpacing.lg,
            ),
            title: Text(person.playerName),
            trailing: person.isPresent
                ? Icon(Icons.check_circle, color: colors.secondary)
                : Text('nog niet aanwezig', style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Groepsbonus nu: ${bonusLabel(walk.presentCount)}. Aanwezig = 15 '
          'minuten samen binnen 40 m. 2 mensen x1,2, 3 x1,35, 4 of meer x1,5.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}
