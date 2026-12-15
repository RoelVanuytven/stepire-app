/// Waarop een ranking sorteert.
enum RankingType {
  /// Rijk: de lengte van de straten in jouw kleur (de hoofdranking).
  empire('empire', 'Rijk'),

  /// Alle punten in het gebied.
  points('points', 'Punten');

  const RankingType(this.apiValue, this.label);

  /// Waarde voor `?type=` in de API.
  final String apiValue;

  /// Tekst op de knop.
  final String label;
}
