/// Waarop de lusplanner zoekt.
enum LoopGoal {
  /// Een lus van ongeveer zoveel km (vrij te kiezen, ook met een komma).
  distance('Afstand', 'km'),

  /// Een lus die minstens zoveel punten oplevert.
  points('Punten', 'punten');

  const LoopGoal(this.label, this.unit);

  /// Tekst op de knop.
  final String label;

  /// Eenheid achter het invulveld.
  final String unit;
}
