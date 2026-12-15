import 'package:stepire_app/models/municipality_empire.dart';

/// Een speler, zoals `GET /players/me` hem teruggeeft.
class Player {
  const Player({
    required this.playerId,
    required this.playerName,
    required this.email,
    required this.color,
    this.empireMeters = 0,
    this.points = 0,
    this.empireByMunicipality = const [],
  });

  /// API -> app: maakt een [Player] uit JSON.
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      playerId: json['playerId'] as String,
      playerName: json['playerName'] as String,
      email: json['email'] as String? ?? '',
      color: json['color'] as String,
      empireMeters: (json['empireMeters'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      empireByMunicipality:
          (json['empireByMunicipality'] as List<dynamic>? ?? const [])
              .map(
                (item) =>
                    MunicipalityEmpire.fromJson(item as Map<String, dynamic>),
              )
              .toList(),
    );
  }

  /// Unieke sleutel van de speler (UUID).
  final String playerId;

  /// Naam die andere spelers zien.
  final String playerName;

  /// E-mailadres waarmee de speler inlogt.
  final String email;

  /// Kleur op de kaart, als `#RRGGBB`.
  final String color;

  /// Lengte in meter van alle straten in de kleur van de speler.
  final int empireMeters;

  /// Totaal aantal punten.
  final int points;

  /// Hoeveel meter straat de speler per gemeente bezit.
  final List<MunicipalityEmpire> empireByMunicipality;

  /// App -> opslag: om het profiel op het toestel te bewaren.
  Map<String, dynamic> toJson() {
    return {
      'playerId': playerId,
      'playerName': playerName,
      'email': email,
      'color': color,
      'empireMeters': empireMeters,
      'points': points,
      'empireByMunicipality': empireByMunicipality
          .map((item) => item.toJson())
          .toList(),
    };
  }
}
