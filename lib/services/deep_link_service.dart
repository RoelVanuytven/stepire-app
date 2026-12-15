import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Links waarmee de app geopend wordt, zoals de QR-code van een
/// groepswandeling (`stepire://groepswandeling/K7Q2MX`) gescand met de
/// camera van de gsm. Enkel op Android; elders (en in tests) komen er nooit
/// links.
class DeepLinkService {
  DeepLinkService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('stepire/links');

  final MethodChannel _channel;
  final StreamController<String> _links = StreamController.broadcast();
  bool _isListening = false;

  /// Links die binnenkomen terwijl de app al open is.
  Stream<String> get links {
    if (!_isListening && _isAndroid) {
      _isListening = true;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'link' && call.arguments is String) {
          _links.add(call.arguments as String);
        }
      });
    }
    return _links.stream;
  }

  /// De link waarmee de app gestart werd, of null.
  Future<String?> initialLink() async {
    if (!_isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('initialLink');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Stopt met luisteren.
  Future<void> dispose() => _links.close();

  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;
}
