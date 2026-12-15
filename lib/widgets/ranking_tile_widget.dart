import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';

/// Eén speler in een ranking: plaats, kleur, naam, titel, rijk en punten.
/// Jouw eigen lijn valt op door een andere achtergrond én het woord "jij".
class RankingTileWidget extends StatelessWidget {
  const RankingTileWidget({super.key, required this.entry, this.onReport});

  /// De lijn van de ranking.
  final RankingEntry entry;

  /// Lang drukken op een andere speler: zijn naam melden (optioneel).
  final ValueChanged<RankingEntry>? onReport;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String? title = entry.title;
    final String details =
        '${Formatters.distance(entry.empireMeters)} rijk · ${entry.points} punten';

    return Card(
      color: entry.isMe ? colors.primaryContainer : null,
      child: ListTile(
        onLongPress: entry.isMe || onReport == null
            ? null
            : () => onReport!(entry),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: AppSpacing.xxl,
              child: Text(
                '${entry.rank}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            PlayerAvatarWidget(
              playerName: entry.playerName,
              colorHex: entry.color,
              radius: AppSpacing.lg + AppSpacing.xs,
            ),
          ],
        ),
        title: Text(
          entry.isMe ? '${entry.playerName} (jij)' : entry.playerName,
        ),
        subtitle: Text(details),
        trailing: title == null
            ? null
            : Chip(
                avatar: Icon(Icons.workspace_premium, color: colors.secondary),
                label: Text(title),
                visualDensity: VisualDensity.compact,
              ),
      ),
    );
  }
}
