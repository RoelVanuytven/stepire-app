import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/club_ranking_entry.dart';

/// Eén vereniging in de ranking: plaats, naam, maandscore en kaartstand. Je
/// eigen verenigingen staan in de accentkleur.
class ClubRankingTileWidget extends StatelessWidget {
  const ClubRankingTileWidget({
    super.key,
    required this.entry,
    required this.byEmpire,
  });

  /// De vereniging.
  final ClubRankingEntry entry;

  /// `true` als de ranking op kaartstand staat (dan staat die vooraan).
  final bool byEmpire;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String score = '${entry.monthScore} punten gem. deze maand';
    final String empire = '${Formatters.distance(entry.empireMeters)} straten';
    return Card(
      color: entry.isMine ? colors.primaryContainer : null,
      child: ListTile(
        leading: SizedBox(
          width: AppSpacing.xxl,
          child: Text(
            '${entry.rank}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        title: Text(entry.isMine ? '${entry.name} (jouw club)' : entry.name),
        subtitle: Text(
          '${byEmpire ? empire : score}\n'
          '${entry.activeMembers} van ${entry.memberCount} leden actief · '
          '${byEmpire ? score : empire}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
