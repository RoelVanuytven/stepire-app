/// Het niveau van een ranking.
enum RankingLevel {
  /// Eén straat; de nummer 1 op rijk is de eigenaar.
  street('street', 'Straat'),

  /// Een deelgemeente; de nummer 1 op rijk is Baron.
  district('district', 'Deelgemeente'),

  /// Een gemeente; de nummer 1 op rijk is Burgemeester.
  municipality('municipality', 'Gemeente');

  const RankingLevel(this.apiValue, this.label);

  /// Waarde in het pad `/rankings/{level}/...`.
  final String apiValue;

  /// Tekst op de knop.
  final String label;
}
