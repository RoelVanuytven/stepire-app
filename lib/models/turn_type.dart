/// Soort instructie in een lus (`turn` in `GET /map/loops`, sinds contract
/// 0.16.0). Rechts = met de klok mee.
enum TurnType {
  /// Vertrek: de eerste straat.
  start('START', ''),

  /// Rechtdoor een andere straat in (minder dan 25°).
  straight('STRAIGHT', 'rechtdoor'),

  /// Flauwe bocht naar links (25° tot 60°).
  slightLeft('SLIGHT_LEFT', 'schuin links'),

  /// Flauwe bocht naar rechts (25° tot 60°).
  slightRight('SLIGHT_RIGHT', 'schuin rechts'),

  /// Linksaf (60° tot 150°).
  left('LEFT', 'linksaf'),

  /// Rechtsaf (60° tot 150°).
  right('RIGHT', 'rechtsaf'),

  /// Omkeren (150° of meer).
  uTurn('U_TURN', 'omkeren'),

  /// Terug aan het vertrekpunt.
  finish('FINISH', '');

  const TurnType(this.apiValue, this.spoken);

  /// De waarde in de API.
  final String apiValue;

  /// Hoe de app het zegt, bv. "linksaf" (leeg bij start en einde).
  final String spoken;

  /// Leest de waarde uit de API; onbekend wordt [straight].
  static TurnType fromApi(String? value) => TurnType.values.firstWhere(
    (type) => type.apiValue == value,
    orElse: () => TurnType.straight,
  );
}
