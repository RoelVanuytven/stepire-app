/// Hoe de punten van een wandeling zijn opgebouwd, zoals de server ze
/// rekende. De delen tellen op tot het totaal.
class PointsBreakdown {
  const PointsBreakdown({
    required this.basePoints,
    required this.fullStreetPoints,
    required this.discoveryPoints,
    required this.weatherPoints,
    this.treasurePoints = 0,
    this.groupPoints = 0,
    this.goldenPoints = 0,
    this.birthdayPoints = 0,
  });

  /// Leest `breakdown` uit het antwoord van de server.
  factory PointsBreakdown.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return PointsBreakdown(
      basePoints: read('basePoints'),
      fullStreetPoints: read('fullStreetPoints'),
      discoveryPoints: read('discoveryPoints'),
      weatherPoints: read('weatherPoints'),
      treasurePoints: read('treasurePoints'),
      groupPoints: read('groupPoints'),
      goldenPoints: read('goldenPoints'),
      birthdayPoints: read('birthdayPoints'),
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

  /// De schatkist van vandaag (+50).
  final int treasurePoints;

  /// Extra van de groepsbonus (x1,2 tot x1,5).
  final int groupPoints;

  /// Extra voor een gouden straat (x3).
  final int goldenPoints;

  /// Extra voor een jarige straat (x3, x5 bij een rond jubileum).
  final int birthdayPoints;

  /// Alle punten samen.
  int get total =>
      basePoints +
      fullStreetPoints +
      discoveryPoints +
      weatherPoints +
      treasurePoints +
      groupPoints +
      goldenPoints +
      birthdayPoints;
}
