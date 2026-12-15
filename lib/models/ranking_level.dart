/// Het niveau van een ranking.
enum RankingLevel {
  /// Eén straat; de nummer 1 op rijk is de eigenaar.
  street('street', 'Straat'),

  /// Een deelgemeente; de nummer 1 op rijk is Baron.
  district('district', 'Deelgemeente'),

  /// Een gemeente; de nummer 1 op rijk is Burgemeester.
  municipality('municipality', 'Gemeente'),

  /// Een provincie; de nummer 1 op rijk is Gouverneur.
  province('province', 'Provincie'),

  /// Heel België; de nummer 1 op rijk is Koning.
  country('country', 'Land');

  const RankingLevel(this.apiValue, this.label);

  /// Waarde in het pad `/rankings/{level}/...`.
  final String apiValue;

  /// Tekst op de knop.
  final String label;
}
