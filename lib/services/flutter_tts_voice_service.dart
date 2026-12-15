import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:stepire_app/services/voice_service.dart';

/// Spreekt met de spraakmotor van de gsm (flutter_tts): Nederlands, liefst
/// met een Belgische stem, zonder internet en zonder sleutel.
///
/// Op Android geldt de stem als navigatie (`USAGE_ASSISTANCE_NAVIGATION_GUIDANCE`)
/// en vraagt elke zin even de audiofocus met "ducking": muziek wordt stiller
/// en komt daarna terug. Via oortjes of Bluetooth werkt het vanzelf.
/// De spraakmotor start pas bij de eerste zin, zodat schermen zonder spraak
/// (en tests) er niets van merken.
class FlutterTtsVoiceService implements VoiceService {
  /// Spreeksnelheid (0–1); 0,5 is de gewone snelheid op Android.
  static const double speechRate = 0.5;

  FlutterTts? _tts;

  Future<FlutterTts> _ready() async {
    final FlutterTts? existing = _tts;
    if (existing != null) return existing;
    final FlutterTts tts = FlutterTts();
    await tts.awaitSpeakCompletion(true);
    final bool flemish = await tts.isLanguageAvailable('nl-BE') == true;
    await tts.setLanguage(flemish ? 'nl-BE' : 'nl-NL');
    await tts.setSpeechRate(speechRate);
    if (_isAndroid) await tts.setAudioAttributesForNavigation();
    _tts = tts;
    return tts;
  }

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> speak(String text) async {
    final FlutterTts tts = await _ready();
    await tts.speak(text, focus: _isAndroid);
  }

  @override
  Future<void> stop() async {
    await _tts?.stop();
  }
}
