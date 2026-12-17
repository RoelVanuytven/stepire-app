import 'package:latlong2/latlong.dart';

/// Een privacyzone rond je huis: GPS-punten binnen deze cirkel tellen mee
/// voor afstand en punten, maar gaan gemerkt (`hidden`) naar de server, die
/// ze nooit in je spoor bewaart: niemand ziet op de kaart waar je woont.
class PrivacyZone {
  const PrivacyZone({required this.center, this.radiusMeters = defaultRadius});

  /// Leest de zone terug van de gsm.
  factory PrivacyZone.fromJson(Map<String, dynamic> json) {
    return PrivacyZone(
      center: LatLng(
        (json['lat'] as num).toDouble(),
        (json['lon'] as num).toDouble(),
      ),
      radiusMeters: (json['radiusMeters'] as num?)?.toDouble() ?? defaultRadius,
    );
  }

  /// Standaardstraal in meter.
  static const double defaultRadius = 200;

  static const Distance _distance = Distance();

  /// Midden (je huis).
  final LatLng center;

  /// Straal in meter.
  final double radiusMeters;

  /// Ligt [point] in de zone?
  bool contains(LatLng point) =>
      _distance.as(LengthUnit.Meter, center, point) <= radiusMeters;

  /// Om te bewaren.
  Map<String, dynamic> toJson() => {
    'lat': center.latitude,
    'lon': center.longitude,
    'radiusMeters': radiusMeters,
  };
}
