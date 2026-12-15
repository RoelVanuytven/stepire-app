import 'package:flutter/material.dart';
import 'package:stepire_app/models/weather_bonus.dart';

/// Toont de weerbonus van een wandeling, bv. "Regenbonus x1,5". Zonder bonus
/// toont het niets.
class WeatherBonusChipWidget extends StatelessWidget {
  const WeatherBonusChipWidget({super.key, required this.bonus});

  /// De weerbonus.
  final WeatherBonus bonus;

  @override
  Widget build(BuildContext context) {
    if (bonus == WeatherBonus.none) {
      return const SizedBox.shrink();
    }
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String factor = bonus.multiplier.toString().replaceAll('.', ',');
    return Chip(
      avatar: Icon(
        bonus == WeatherBonus.rain ? Icons.water_drop : Icons.ac_unit,
        color: colors.tertiary,
      ),
      label: Text('${bonus.label} x$factor'),
    );
  }
}
