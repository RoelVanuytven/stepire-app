import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/ranking_type.dart';

/// Eén lijn van een ranking, zoals `GET /rankings/{level}/{areaId}` ze
/// teruggeeft.
class RankingEntry {
  const RankingEntry({
    required this.rank,
    required this.playerName,
    required this.color,
    required this.empireMeters,
    required this.points,
    required this.isMe,
    this.title,
  });

  /// API -> app.
  factory RankingEntry.fromJson(Map<String, dynamic> json) {
    return RankingEntry(
      rank: (json['rank'] as num).toInt(),
      playerName: json['playerName'] as String,
      color: json['color'] as String? ?? '',
      empireMeters: (json['empireMeters'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      title: json['title'] as String?,
      isMe: json['isMe'] as bool? ?? false,
    );
  }

  /// Plaats in de volledige ranking (ook als er gezocht wordt).
  final int rank;

  /// Naam van de speler.
  final String playerName;

  /// Kleur van de speler als `#RRGGBB`.
  final String color;

  /// Rijk in het gebied, in meter.
  final int empireMeters;

  /// Punten in het gebied.
  final int points;

  /// Eigenaar, Baron of Burgemeester voor de nummer 1 op rijk; anders `null`.
  final String? title;

  /// `true` als dit de ingelogde speler is.
  final bool isMe;

  /// Rijk als tekst, bv. `1,2 km rijk`.
  String get empireLabel => '${Formatters.distance(empireMeters)} rijk';

  /// Punten als tekst, bv. `458 punten`.
  String get pointsLabel => '$points punten';

  /// Eerst de waarde waarop de ranking sorteert, dan de andere. Zo zie je
  /// meteen waarom iemand hoger staat.
  List<String> labelsFor(RankingType type) => switch (type) {
    RankingType.empire => [empireLabel, pointsLabel],
    RankingType.points => [pointsLabel, empireLabel],
  };
}
