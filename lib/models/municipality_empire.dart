/// Hoeveel meter straat een speler in één gemeente bezit.
class MunicipalityEmpire {
  const MunicipalityEmpire({
    required this.municipalityId,
    required this.empireMeters,
  });

  /// Leest één item van `empireByMunicipality`.
  factory MunicipalityEmpire.fromJson(Map<String, dynamic> json) {
    return MunicipalityEmpire(
      municipalityId: json['municipalityId'] as String,
      empireMeters: (json['empireMeters'] as num?)?.toInt() ?? 0,
    );
  }

  /// Bv. `balen`.
  final String municipalityId;

  /// Meter straat die de speler er bezit.
  final int empireMeters;

  /// Om mee te bewaren op het toestel.
  Map<String, dynamic> toJson() => {
    'municipalityId': municipalityId,
    'empireMeters': empireMeters,
  };
}
