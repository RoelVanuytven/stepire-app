// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/config/firebase_config.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/push_messaging.dart';

/// Pushmeldingen: meldt deze gsm aan bij de backend na het inloggen en af bij
/// het uitloggen. Staat uit zonder Firebase-gegevens ([FirebaseConfig]) en
/// buiten Android.
class PushService {
  PushService({
    required ApiClient apiClient,
    PushMessaging? messaging,
    bool? enabled,
  }) : _apiClient = apiClient,
       _messaging = messaging ?? PushMessaging(),
       _enabled =
           enabled ??
           (!kIsWeb && Platform.isAndroid && FirebaseConfig.isConfigured);

  final ApiClient _apiClient;
  final PushMessaging _messaging;
  final bool _enabled;
  final List<StreamSubscription<String>> _subscriptions = [];
  String? _token;

  /// Het aangemelde token, of null.
  String? get token => _token;

  /// Start Firebase en meldt deze gsm aan. [onMessage] krijgt de tekst van
  /// meldingen die binnenkomen terwijl de app open is. Een fout houdt de app
  /// nooit tegen: dan komen de meldingen enkel in de lijst.
  Future<void> start({ValueChanged<String>? onMessage}) async {
    if (!_enabled) return;
    try {
      if (!await _messaging.start()) return;
      final String? token = await _messaging.token();
      if (token != null) await _register(token);
      _subscriptions.add(_messaging.onTokenRefresh.listen(_register));
      if (onMessage != null) {
        _subscriptions.add(_messaging.onForegroundMessage.listen(onMessage));
      }
    } on Exception {
      // Firebase of de backend niet bereikbaar: geen push, de app werkt.
    }
  }

  /// Meldt deze gsm af (vóór het uitloggen, met het token van de speler).
  Future<void> stop() async {
    for (final StreamSubscription<String> subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    final String? token = _token;
    _token = null;
    if (token == null) return;
    try {
      await _apiClient.delete(
        '/notifications/devices/${Uri.encodeComponent(token)}',
      );
    } on ApiException {
      // Afmelden mislukt: de server ruimt het token later op.
    }
  }

  Future<void> _register(String token) async {
    try {
      await _apiClient.postJson('/notifications/devices', {
        'token': token,
        'platform': 'android',
      });
      _token = token;
    } on ApiException {
      // Later opnieuw (bij de volgende start van de app).
    }
  }
}
