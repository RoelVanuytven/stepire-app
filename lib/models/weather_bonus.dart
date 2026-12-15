/// De weerbonus van een wandeling: regen of vrieskou gaf x1,5 op de punten.
enum WeatherBonus {
  /// Geen bonus.
  none('NONE', ''),

  /// Het regende tijdens de wandeling (radar).
  rain('RAIN', 'Regenbonus'),

  /// Het vroor tijdens de wandeling (onder 0 °C).
  frost('FROST', 'Vrieskoubonus');

  const WeatherBonus(this.apiValue, this.label);

  /// Waarde zoals de API ze stuurt.
  final String apiValue;

  /// Tekst voor de speler.
  final String label;

  /// Vermenigvuldiging van de punten (zelfde regel als de backend).
  double get multiplier => this == none ? 1 : 1.5;

  /// API -> app. Een onbekende of ontbrekende waarde is geen bonus.
  static WeatherBonus fromApi(String? value) {
    return WeatherBonus.values.firstWhere(
      (bonus) => bonus.apiValue == value,
      orElse: () => none,
    );
  }
}
