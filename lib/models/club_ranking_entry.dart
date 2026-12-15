/// Eén vereniging (groep) in de ranking van de verenigingen.
class ClubRankingEntry {
  const ClubRankingEntry({
    required this.rank,
    required this.groupId,
    required this.name,
    required this.memberCount,
    required this.activeMembers,
    required this.monthScore,
    required this.empireMeters,
    required this.isMine,
  });

  /// Leest één item van `GET /groups/rankings`.
  factory ClubRankingEntry.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return ClubRankingEntry(
      rank: read('rank'),
      groupId: json['groupId'] as String,
      name: json['name'] as String,
      memberCount: read('memberCount'),
      activeMembers: read('activeMembers'),
      monthScore: read('monthScore'),
      empireMeters: read('empireMeters'),
      isMine: json['isMine'] as bool? ?? false,
    );
  }

  /// Plaats.
  final int rank;

  /// De groep.
  final String groupId;

  /// Naam.
  final String name;

  /// Aantal leden.
  final int memberCount;

  /// Leden met punten deze maand.
  final int activeMembers;

  /// Gemiddelde punten per deelnemer deze maand.
  final int monthScore;

  /// Straten van alle leden samen, in meter.
  final int empireMeters;

  /// Je bent lid.
  final bool isMine;
}
