import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Batterijoptimalisatie van Android. Staat die aan voor Stepire, dan kan de
/// gsm de opname stilleggen als het scherm lang uit is. Vraagt hoogstens één
/// keer per keer dat de app open is.
class BatteryService {
  BatteryService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('stepire/battery');

  final MethodChannel _channel;
  static bool _hasAsked = false;

  /// `true` als we de speler nu best vragen de optimalisatie uit te zetten:
  /// ze staat aan en we vroegen het deze keer nog niet. Op andere toestellen
  /// (en in tests) altijd `false`.
  Future<bool> shouldAsk() async {
    if (_hasAsked || kIsWeb || !Platform.isAndroid) return false;
    try {
      final bool? isIgnoring = await _channel.invokeMethod<bool>(
        'isIgnoringOptimizations',
      );
      _hasAsked = true;
      return isIgnoring == false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Vraagt Android rechtstreeks om Stepire uit te zonderen (één tik op
  /// *Toestaan*). Lukt dat niet op dit toestel, dan opent de lijst van apps.
  Future<void> openSettings() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('requestIgnoreOptimizations');
    } on MissingPluginException {
      // Geen Android-kant (tests): niets te doen.
    } on PlatformException {
      try {
        await _channel.invokeMethod<void>('openOptimizationSettings');
      } on PlatformException {
        // Geen instellingenscherm: niets aan te doen.
      }
    }
  }
}
