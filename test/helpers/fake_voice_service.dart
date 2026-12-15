import 'package:stepire_app/services/voice_service.dart';

/// Nagemaakte spraakmotor voor tests: onthoudt wat er gezegd zou zijn.
class FakeVoiceService implements VoiceService {
  /// Alle zinnen, in volgorde.
  final List<String> spoken = [];

  /// Hoe vaak [stop] gevraagd werd.
  int stops = 0;

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {
    stops++;
  }
}
