// De backend stuurt naar een registratietoken (FCM HTTP v1, veld "token").
// De nieuwe weg met de Firebase-installatie-id (register/onRegistered) zet de
// tokens uit; die gebruiken we bewust (nog) niet.
// ignore_for_file: deprecated_member_use

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:stepire_app/config/firebase_config.dart';

/// Wat de app van Firebase Cloud Messaging gebruikt. Een eigen klasse, zodat
/// tests zonder Firebase kunnen ([PushService] krijgt een nagemaakte versie).
class PushMessaging {
  /// Start Firebase en vraagt toestemming voor meldingen (Android 13+).
  /// `false` als dat niet lukte of de speler weigerde.
  Future<bool> start() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: FirebaseConfig.options);
    }
    final NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission();
    return settings.authorizationStatus != AuthorizationStatus.denied;
  }

  /// Het token van deze gsm, of null.
  Future<String?> token() => FirebaseMessaging.instance.getToken();

  /// Nieuwe tokens (Firebase vervangt ze af en toe).
  Stream<String> get onTokenRefresh =>
      FirebaseMessaging.instance.onTokenRefresh;

  /// Meldingen die binnenkomen terwijl de app open is: de tekst.
  Stream<String> get onForegroundMessage => FirebaseMessaging.onMessage
      .map((message) => message.notification?.body ?? '')
      .where((text) => text.isNotEmpty);
}
