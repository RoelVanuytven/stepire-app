/// Hoe de punten van een wandeling zijn opgebouwd, zoals de server ze
/// rekende. De vier delen tellen op tot het totaal.
class PointsBreakdown {
  const PointsBreakdown({
    required this.basePoints,
    required this.fullStreetPoints,
    required this.discoveryPoints,
    required this.weatherPoints,
  });

  /// Leest `breakdown` uit het antwoord van de server.
  factory PointsBreakdown.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return PointsBreakdown(
      basePoints: read('basePoints'),
      fullStreetPoints: read('fullStreetPoints'),
      discoveryPoints: read('discoveryPoints'),
      weatherPoints: read('weatherPoints'),
    );
  }

  /// Wandelen: 1 punt per 10 m in een straat.
  final int basePoints;

  /// Extra voor straten die je (bijna) helemaal wandelde (+25%).
  final int fullStreetPoints;

  /// Extra voor straten waar je voor het eerst kwam (x2).
  final int discoveryPoints;

  /// Extra door regen of vrieskou (x1,5).
  final int weatherPoints;

  /// Alle punten samen.
  int get total =>
      basePoints + fullStreetPoints + discoveryPoints + weatherPoints;
}
