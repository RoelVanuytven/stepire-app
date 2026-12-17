/// Eén GPS-meting tijdens een wandeling.
class GpsPoint {
  const GpsPoint({
    required this.lat,
    required this.lon,
    required this.time,
    required this.accuracyMeters,
    this.hidden = false,
  });

  /// Leest een punt terug (wachtrij op de gsm).
  factory GpsPoint.fromJson(Map<String, dynamic> json) {
    return GpsPoint(
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      time: DateTime.parse(json['time'] as String),
      accuracyMeters: (json['accuracyMeters'] as num?)?.toDouble() ?? 0,
      hidden: json['hidden'] == true,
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

  /// Ligt in je privacyzone: telt mee voor afstand en punten, maar de server
  /// bewaart en toont dit punt nooit in je spoor.
  final bool hidden;

  /// Hetzelfde punt, gemerkt als verborgen (privacyzone).
  GpsPoint asHidden() => GpsPoint(
    lat: lat,
    lon: lon,
    time: time,
    accuracyMeters: accuracyMeters,
    hidden: true,
  );

  /// App -> API: zoals `POST /walks` het verwacht. De tijd gaat altijd in
  /// UTC, zodat de server niet hoeft te raden welke tijdzone het is.
  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lon': lon,
      'time': time.toUtc().toIso8601String(),
      'accuracyMeters': accuracyMeters,
      if (hidden) 'hidden': true,
    };
  }
}
