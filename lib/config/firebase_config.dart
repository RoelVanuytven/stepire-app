import 'package:firebase_core/firebase_core.dart';

/// Gegevens van het Firebase-project voor pushmeldingen. Ze komen bij het
/// bouwen binnen via `--dart-define` (in de CI uit de geheimen van GitHub),
/// zodat er niets van Firebase in Git staat. In de CI haalt de job online-apk ze
/// uit het geheim GOOGLE_SERVICES_JSON (de inhoud van google-services.json):
///
/// ```
/// flutter build apk --dart-define=FIREBASE_API_KEY=... \
///   --dart-define=FIREBASE_APP_ID=... --dart-define=FIREBASE_SENDER_ID=... \
///   --dart-define=FIREBASE_PROJECT_ID=...
/// ```
///
/// Zonder deze gegevens (bv. in de emulator of in tests) staat push uit.
class FirebaseConfig {
  const FirebaseConfig._();

  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const String _projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );

  /// `true` als alle gegevens meegegeven zijn.
  static bool get isConfigured =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _senderId.isNotEmpty &&
      _projectId.isNotEmpty;

  /// De gegevens voor `Firebase.initializeApp`.
  static FirebaseOptions get options => const FirebaseOptions(
    apiKey: _apiKey,
    appId: _appId,
    messagingSenderId: _senderId,
    projectId: _projectId,
  );
}
