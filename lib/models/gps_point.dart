/// Eén GPS-meting tijdens een wandeling.
class GpsPoint {
  const GpsPoint({
    required this.lat,
    required this.lon,
    required this.time,
    required this.accuracyMeters,
  });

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
