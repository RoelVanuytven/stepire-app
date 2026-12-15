/// Instellingen van de updatecheck.
///
/// De CI bouwt de test-APK met `--dart-define=APP_BUILD=<buildnummer>`. Een
/// lokale build (`flutter run`) heeft geen buildnummer (0) en controleert dus
/// niets.
class UpdateConfig {
  const UpdateConfig._();

  /// Buildnummer van deze app (= versionCode van de APK), of 0.
  static const int appBuild = int.fromEnvironment('APP_BUILD');

  /// Waar de CI de gegevens van de nieuwste test-APK zet.
  static const String versionUrl = String.fromEnvironment(
    'UPDATE_URL',
    defaultValue:
        'https://github.com/RoelVanuytven/stepire-app/releases/download/test-apk/version.json',
  );

  /// Hoogstens één keer per zoveel tijd kijken (bij starten en terugkeren).
  static const Duration checkInterval = Duration(minutes: 30);
}
