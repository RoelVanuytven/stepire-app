/// Een straat waarin een wandeling punten opleverde.
class WalkStreet {
  const WalkStreet({
    required this.streetId,
    required this.name,
    required this.points,
    required this.conquered,
    this.coveragePercent,
  });

  /// API -> app.
  factory WalkStreet.fromJson(Map<String, dynamic> json) {
    return WalkStreet(
      streetId: json['streetId'] as String,
      name: json['name'] as String,
      points: (json['points'] as num?)?.toInt() ?? 0,
      conquered: json['conquered'] as bool? ?? false,
      coveragePercent: (json['coveragePercent'] as num?)?.toInt(),
    );
  }

  /// Sleutel van de straat.
  final String streetId;

  /// Straatnaam.
  final String name;

  /// Punten in deze straat.
  final int points;

  /// `true` als de speler door deze wandeling eigenaar werd.
  final bool conquered;

  /// Hoeveel procent van de straat je deze wandeling wandelde, of null bij
  /// oudere wandelingen.
  final int? coveragePercent;
}
