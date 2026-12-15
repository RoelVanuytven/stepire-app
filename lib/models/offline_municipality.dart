/// Een gemeente die op de gsm bewaard is voor offline gebruik.
class OfflineMunicipality {
  const OfflineMunicipality({
    required this.municipalityId,
    required this.name,
    required this.streetCount,
    required this.savedAt,
  });

  /// Leest één item uit het overzicht op de gsm.
  factory OfflineMunicipality.fromJson(Map<String, dynamic> json) {
    return OfflineMunicipality(
      municipalityId: json['municipalityId'] as String,
      name: json['name'] as String? ?? '',
      streetCount: (json['streetCount'] as num?)?.toInt() ?? 0,
      savedAt: DateTime.parse(json['savedAt'] as String).toLocal(),
    );
  }

  /// Bv. `balen`.
  final String municipalityId;

  /// Bv. Balen.
  final String name;

  /// Aantal bewaarde straten.
  final int streetCount;

  /// Wanneer gedownload.
  final DateTime savedAt;

  /// Om te bewaren.
  Map<String, dynamic> toJson() => {
    'municipalityId': municipalityId,
    'name': name,
    'streetCount': streetCount,
    'savedAt': savedAt.toUtc().toIso8601String(),
  };
}
