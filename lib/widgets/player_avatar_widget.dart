import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';

/// Rond bolletje in de kleur van de speler met zijn eerste letter erin.
/// Herbruikbaar in het profiel en later in de rankings en groepen.
class PlayerAvatarWidget extends StatelessWidget {
  const PlayerAvatarWidget({
    super.key,
    required this.playerName,
    required this.colorHex,
    this.radius = 28,
  });

  /// Naam van de speler; de eerste letter komt in het bolletje.
  final String playerName;

  /// Kleur van de speler als `#RRGGBB`.
  final String colorHex;

  /// Straal van het bolletje.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final String initial = playerName.isEmpty
        ? '?'
        : playerName.characters.first.toUpperCase();

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.fromHex(colorHex),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontSize: radius * 0.9,
        ),
      ),
    );
  }
}
