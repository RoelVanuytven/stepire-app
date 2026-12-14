/// Hoe de lijst met wandelingen gesorteerd is.
enum WalkSort {
  /// Nieuwste eerst.
  date('date', 'Datum'),

  /// Meeste punten eerst.
  points('points', 'Punten');

  const WalkSort(this.apiValue, this.label);

  /// Waarde voor `?sort=` in de API.
  final String apiValue;

  /// Tekst op de knop.
  final String label;
}
