import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// De vaste melding tijdens het opnemen (Android): toont live je kilometers
/// en punten, ook op het vergrendelscherm. Op andere toestellen en in tests
/// doet ze niets.
class RecordingNotificationService {
  RecordingNotificationService({MethodChannel? channel, bool? enabled})
    : _channel = channel ?? const MethodChannel('stepire/recording'),
      _enabled = enabled ?? (!kIsWeb && Platform.isAndroid);

  /// Titel van de melding (zelfde als bij de start van de opname).
  static const String title = 'Stepire neemt je wandeling op';

  final MethodChannel _channel;
  final bool _enabled;

  /// Zet [text] in de melding.
  Future<void> show(String text) async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod<void>('update', {
        'title': title,
        'text': text,
      });
    } on PlatformException {
      // Melding niet bij te werken: de vaste tekst blijft staan.
    } on MissingPluginException {
      // Oudere app zonder kanaal.
    }
  }

  /// Haalt de melding weg (na het stoppen van de opname).
  Future<void> clear() async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod<void>('clear');
    } on PlatformException {
      // Niets aan te doen.
    } on MissingPluginException {
      // Oudere app zonder kanaal.
    }
  }
}
