import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';
import 'package:stepire_app/widgets/stat_widget.dart';

/// Kaart bovenaan het profiel: bolletje in de kleur van de speler, naam,
/// e-mailadres en de twee cijfers van het spel (rijk en punten).
class ProfileHeaderWidget extends StatelessWidget {
  const ProfileHeaderWidget({super.key, required this.player});

  /// De ingelogde speler.
  final Player player;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String empire = (player.empireMeters / 1000).toStringAsFixed(1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                PlayerAvatarWidget(
                  playerName: player.playerName,
                  colorHex: player.color,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(player.playerName, style: textTheme.titleLarge),
                      Text(player.email, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: StatWidget(
                    icon: Icons.castle_outlined,
                    value: '${empire.replaceAll('.', ',')} km',
                    label: 'Jouw rijk',
                  ),
                ),
                Expanded(
                  child: StatWidget(
                    icon: Icons.star_outline,
                    value: '${player.points}',
                    label: 'Punten',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
