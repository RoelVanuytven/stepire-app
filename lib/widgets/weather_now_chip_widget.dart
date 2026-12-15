import 'package:flutter/material.dart';
import 'package:stepire_app/models/weather_bonus.dart';
import 'package:stepire_app/models/weather_now.dart';

/// Chip met het weer van nu: de weerbonus die je nu krijgt ("Regen x1,5"),
/// of de temperatuur als er geen bonus is. Zonder gekend weer: niets.
class WeatherNowChipWidget extends StatelessWidget {
  const WeatherNowChipWidget({super.key, required this.weather});

  /// Het weer van nu, of null.
  final WeatherNow? weather;

  @override
  Widget build(BuildContext context) {
    final WeatherNow? now = weather;
    if (now == null) return const SizedBox.shrink();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double? celsius = now.temperatureCelsius;
    final String temperature = celsius == null
        ? ''
        : '${celsius.toStringAsFixed(0).replaceAll('-0', '0')} °C';
    final String label = switch (now.bonus) {
      WeatherBonus.rain => 'Regen x1,5',
      WeatherBonus.frost => 'Vrieskou x1,5',
      WeatherBonus.none =>
        temperature.isEmpty
            ? 'Geen weerbonus'
            : 'Geen weerbonus · $temperature',
    };
    return Chip(
      avatar: Icon(
        switch (now.bonus) {
          WeatherBonus.rain => Icons.water_drop,
          WeatherBonus.frost => Icons.ac_unit,
          WeatherBonus.none => Icons.wb_cloudy_outlined,
        },
        color: now.bonus == WeatherBonus.none
            ? colors.onSurfaceVariant
            : colors.tertiary,
      ),
      label: Text(label),
    );
  }
}
