/// Het nieuwste radarbeeld voor de kaart.
class RadarImage {
  const RadarImage({
    required this.tileUrl,
    required this.time,
    required this.attribution,
  });

  /// Leest het antwoord van `GET /weather/radar`.
  factory RadarImage.fromJson(Map<String, dynamic> json) {
    return RadarImage(
      tileUrl: json['tileUrl'] as String,
      time: DateTime.parse(json['time'] as String).toLocal(),
      attribution: json['attribution'] as String? ?? '',
    );
  }

  /// Adres van de tegels met `{z}`, `{x}` en `{y}`.
  final String tileUrl;

  /// Tijd van het beeld.
  final DateTime time;

  /// Bronvermelding om te tonen.
  final String attribution;
}
