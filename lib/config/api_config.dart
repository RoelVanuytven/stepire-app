/// Centrale plaats voor het adres van de backend (de API-gateway).
///
/// Standaard wijst dit naar de gateway op je eigen pc, gezien vanuit de
/// Android-emulator (10.0.2.2 = localhost van de pc). Een ander adres geef je
/// mee bij het starten, zonder de code aan te passen:
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8083
/// ```
class ApiConfig {
  const ApiConfig._();

  /// Basisadres van de gateway, zonder schuine streep op het einde.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8083',
  );

  /// Hoe lang de app op een antwoord wacht.
  static const Duration timeout = Duration(seconds: 10);
}
