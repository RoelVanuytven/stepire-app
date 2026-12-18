import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';

/// Podium voor de top 3 van een ranking: nummer 1 in het midden en het
/// hoogst, nummer 2 links, nummer 3 rechts. Onder elke naam staat eerst de
/// waarde waarop gesorteerd wordt (rijk of punten), kleiner de andere.
class RankingPodiumWidget extends StatelessWidget {
  const RankingPodiumWidget({
    super.key,
    required this.top,
    this.type = RankingType.empire,
  });

  /// De eerste drie van de ranking, in volgorde.
  final List<RankingEntry> top;

  /// Waarop de ranking sorteert.
  final RankingType type;

  @override
  Widget build(BuildContext context) {
    assert(top.length == 3, 'Een podium heeft drie spelers.');
    return Semantics(
      label:
          'Podium op ${type.label.toLowerCase()}: '
          '1 ${top[0].playerName}, ${top[0].labelsFor(type).first}; '
          '2 ${top[1].playerName}, ${top[1].labelsFor(type).first}; '
          '3 ${top[2].playerName}, ${top[2].labelsFor(type).first}',
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _place(context, top[1], AppSpacing.xxl + AppSpacing.sm),
            ),
            Expanded(
              child: _place(context, top[0], AppSpacing.xxl + AppSpacing.xl),
            ),
            Expanded(
              child: _place(context, top[2], AppSpacing.xl + AppSpacing.sm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _place(BuildContext context, RankingEntry entry, double height) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isFirst = entry.rank == 1;
    final List<String> labels = entry.labelsFor(type);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst)
          Icon(Icons.emoji_events, color: colors.secondary)
        else
          const SizedBox(height: AppSpacing.xl),
        const SizedBox(height: AppSpacing.xs),
        PlayerAvatarWidget(
          playerName: entry.playerName,
          colorHex: entry.color,
          radius: isFirst ? AppSpacing.xl + AppSpacing.xs : AppSpacing.xl,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          entry.isMe ? '${entry.playerName} (jij)' : entry.playerName,
          style: theme.textTheme.titleSmall,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(labels.first, style: theme.textTheme.titleMedium),
        Text(
          labels.last,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isFirst ? colors.secondary : colors.surfaceContainerHighest,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSpacing.sm),
            ),
          ),
          child: Text(
            '${entry.rank}',
            style: theme.textTheme.titleLarge?.copyWith(
              color: isFirst ? colors.onSecondary : colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
