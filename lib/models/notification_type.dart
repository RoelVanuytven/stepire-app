/// Soorten meldingen.
enum NotificationType {
  /// Iemand veroverde jouw straat.
  streetLost('STREET_LOST'),

  /// 1%-regel: een dag niet actief.
  streetsDecayed('STREETS_DECAYED'),

  /// Schild verdiend.
  shieldEarned('SHIELD_EARNED'),

  /// Schild gebruikt.
  shieldUsed('SHIELD_USED'),

  /// Schatkist gevonden.
  treasureFound('TREASURE_FOUND'),

  /// Een soort die deze versie van de app nog niet kent.
  other('');

  const NotificationType(this.apiValue);

  /// Zoals de server het schrijft.
  final String apiValue;

  /// Leest de soort; onbekend wordt [other].
  static NotificationType fromApi(String? value) {
    return NotificationType.values.firstWhere(
      (type) => type.apiValue == value,
      orElse: () => other,
    );
  }
}
