/// Een deelgemeente (bv. Olmen in Balen).
class District {
  const District({required this.districtId, required this.name});

  /// API -> app: maakt een [District] uit JSON.
  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      districtId: json['districtId'] as String,
      name: json['name'] as String,
    );
  }

  /// Vaste sleutel, bv. `balen-olmen`.
  final String districtId;

  /// Naam van de deelgemeente.
  final String name;
}
