import 'package:latlong2/latlong.dart';

/// Je schatkist van vandaag: in een straat waar je nog nooit kwam. Wandel er
/// vóór middernacht door voor [points] extra punten.
class Treasure {
  const Treasure({
    required this.streetId,
    required this.streetName,
    required this.position,
    required this.expiresAt,
    required this.found,
    required this.points,
  });

  /// Leest het antwoord van `GET /treasure`.
  factory Treasure.fromJson(Map<String, dynamic> json) {
    final List<dynamic> position = json['position'] as List<dynamic>;
    return Treasure(
      streetId: json['streetId'] as String,
      streetName: json['streetName'] as String,
      position: LatLng(
        (position[1] as num).toDouble(),
        (position[0] as num).toDouble(),
      ),
      expiresAt: DateTime.parse(json['expiresAt'] as String).toLocal(),
      found: json['found'] as bool? ?? false,
      points: (json['points'] as num?)?.toInt() ?? 0,
    );
  }

  /// De straat met de kist.
  final String streetId;

  /// Naam van die straat.
  final String streetName;

  /// Waar de kist staat.
  final LatLng position;

  /// Middernacht: daarna verdwijnt de kist.
  final DateTime expiresAt;

  /// Vandaag al gevonden.
  final bool found;

  /// Punten voor de kist.
  final int points;
}
