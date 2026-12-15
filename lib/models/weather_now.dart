import 'package:stepire_app/models/weather_bonus.dart';

/// Het weer van nu op een plaats, zoals `GET /weather/bonus` het geeft: welke
/// weerbonus je nu zou krijgen en de temperatuur.
class WeatherNow {
  const WeatherNow({
    required this.bonus,
    this.temperatureCelsius,
    this.raining,
  });

  /// Leest het antwoord van de server.
  factory WeatherNow.fromJson(Map<String, dynamic> json) {
    return WeatherNow(
      bonus: WeatherBonus.fromApi(json['bonus'] as String?),
      temperatureCelsius: (json['temperatureCelsius'] as num?)?.toDouble(),
      raining: json['raining'] as bool?,
    );
  }

  /// De weerbonus die nu geldt.
  final WeatherBonus bonus;

  /// Temperatuur in °C, of null als geen bron antwoordde.
  final double? temperatureCelsius;

  /// Regent het nu (radar)? null als geen radar bereikbaar was.
  final bool? raining;
}
