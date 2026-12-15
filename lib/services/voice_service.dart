/// Spreekt korte zinnen uit, zodat je tijdens het wandelen niet op je gsm
/// hoeft te kijken. De echte versie is `FlutterTtsVoiceService`; tests
/// gebruiken een nep-versie die onthoudt wat er gezegd is.
abstract class VoiceService {
  /// Zegt [text] en wacht tot de zin uitgesproken is.
  Future<void> speak(String text);

  /// Stopt meteen met spreken.
  Future<void> stop();
}
