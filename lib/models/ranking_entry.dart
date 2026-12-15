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
}
