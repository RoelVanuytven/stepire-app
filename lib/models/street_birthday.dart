/// De straat is vandaag jarig: de verjaardag, sterfdag of feestdag van wie
/// of wat de straat haar naam gaf. Telt x3, of x5 bij een rond jubileum.
class StreetBirthday {
  const StreetBirthday({
    required this.title,
    required this.kind,
    required this.multiplier,
    this.years,
  });

  /// Leest `birthday` uit het antwoord van de server.
  factory StreetBirthday.fromJson(Map<String, dynamic> json) {
    return StreetBirthday(
      title: json['title'] as String? ?? '',
      kind: json['kind'] as String? ?? '',
      years: (json['years'] as num?)?.toInt(),
      multiplier: (json['multiplier'] as num?)?.toInt() ?? 3,
    );
  }

  /// Naar wie of wat de straat genoemd is.
  final String title;

  /// GEBOORTE, STERFDAG, FEESTDAG of GEBEURTENIS.
  final String kind;

  /// Hoeveel jaar geleden, of null bij een feestdag.
  final int? years;

  /// 3, of 5 bij een rond jubileum.
  final int multiplier;

  /// `true` bij 100, 150, 200 … jaar.
  bool get isJubilee => multiplier >= 5;

  /// Korte tekst, bv. "200 jaar geleden geboren: Pieter Coutereel".
  String get description {
    final String what = switch (kind) {
      'GEBOORTE' => 'geboren',
      'STERFDAG' => 'gestorven',
      'FEESTDAG' => 'feestdag',
      _ => 'gebeurd',
    };
    if (years == null) return 'Vandaag $what van $title';
    return '$years jaar geleden $what: $title';
  }
}
