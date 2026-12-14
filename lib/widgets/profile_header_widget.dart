import 'package:flutter/material.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';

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
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                PlayerAvatarWidget(
                  playerName: player.playerName,
                  colorHex: player.color,
                ),
                const SizedBox(width: 16),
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
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    icon: Icons.castle_outlined,
                    value: '${empire.replaceAll('.', ',')} km',
                    label: 'Jouw rijk',
                  ),
                ),
                Expanded(
                  child: _Stat(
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

/// Eén cijfer met icoon en uitleg.
class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleMedium),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
