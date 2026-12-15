/// Eén GPS-meting tijdens een wandeling.
class GpsPoint {
  const GpsPoint({
    required this.lat,
    required this.lon,
    required this.time,
    required this.accuracyMeters,
  });

  /// Leest een punt terug (wachtrij op de gsm).
  factory GpsPoint.fromJson(Map<String, dynamic> json) {
    return GpsPoint(
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      time: DateTime.parse(json['time'] as String),
      accuracyMeters: (json['accuracyMeters'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Breedtegraad.
  final double lat;

  /// Lengtegraad.
  final double lon;

  /// Wanneer de gsm deze plaats mat.
  final DateTime time;

  /// Nauwkeurigheid volgens de gsm, in meter (kleiner is beter).
  final double accuracyMeters;

  /// App -> API: zoals `POST /walks` het verwacht. De tijd gaat altijd in
  /// UTC, zodat de server niet hoeft te raden welke tijdzone het is.
  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lon': lon,
      'time': time.toUtc().toIso8601String(),
      'accuracyMeters': accuracyMeters,
    };
  }
}
