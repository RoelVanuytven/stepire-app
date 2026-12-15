/// Een dag uit een straatverhaal, bv. "geboren op 19 maart 1826".
class StoryDate {
  const StoryDate({
    required this.kind,
    required this.month,
    required this.day,
    required this.label,
    this.year,
  });

  /// Leest een dag uit het antwoord van de server.
  factory StoryDate.fromJson(Map<String, dynamic> json) {
    return StoryDate(
      kind: json['kind'] as String? ?? '',
      month: (json['month'] as num?)?.toInt() ?? 1,
      day: (json['day'] as num?)?.toInt() ?? 1,
      year: (json['year'] as num?)?.toInt(),
      label: json['label'] as String? ?? '',
    );
  }

  /// GEBOORTE, STERFDAG, FEESTDAG of GEBEURTENIS.
  final String kind;

  /// Maand (1-12).
  final int month;

  /// Dag (1-31).
  final int day;

  /// Jaar, of null bij een feestdag.
  final int? year;

  /// Tekst van de server.
  final String label;
}
