import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/viewmodels/voice_guide_view_model.dart';
import 'package:stepire_app/viewmodels/voice_phrases.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/fake_voice_service.dart';
import '../helpers/square_loop.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  final DateTime start = DateTime.utc(2026, 12, 15, 17);
  late FakeLocationService location;
  late FakeVoiceService voice;
  late RecordWalkViewModel recording;

  setUp(() {
    location = FakeLocationService();
    voice = FakeVoiceService();
    recording = RecordWalkViewModel(
      locationService: location,
      walkService: WalkService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((_) async => utf8Response(testWalkJson, 201)),
        ),
      ),
    );
  });

  tearDown(() => recording.dispose());

  /// Laat de stream en de spraakwachtrij hun werk doen.
  Future<void> settle() async {
    for (int i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> walk(Iterable<LatLng> points) async {
    int second = 0;
    for (final LatLng here in points) {
      location.emitTrackPoint(
        GpsPoint(
          lat: here.latitude,
          lon: here.longitude,
          time: start.add(Duration(seconds: second += 4)),
          accuracyMeters: 5,
        ),
      );
      await settle();
    }
  }

  test('met een lus: start, afslagen en einde worden gezegd', () async {
    final VoiceGuideViewModel guide = VoiceGuideViewModel(
      viewModel: recording,
      voice: voice,
      loop: SquareLoop.loop(),
    )..start();
    addTearDown(guide.dispose);

    expect(guide.enabled, isTrue);
    expect(guide.banner, 'Vertrek via de Astraat');

    await recording.start();
    await walk(SquareLoop.walk());

    expect(
      voice.spoken.first,
      'Lus van 800 meter gestart. Vertrek via de Astraat.',
    );
    expect(voice.spoken, contains('Nu rechtsaf, Bstraat.'));
    expect(voice.spoken, contains('Over 60 meter rechtsaf: Dstraat.'));
    expect(voice.spoken.last, VoicePhrases.finished);
  });

  test('de balk toont de volgende afslag', () async {
    final VoiceGuideViewModel guide = VoiceGuideViewModel(
      viewModel: recording,
      voice: voice,
      loop: SquareLoop.loop(),
    )..start();
    addTearDown(guide.dispose);

    await recording.start();
    await walk([SquareLoop.at(0, 0), SquareLoop.at(0, 50)]);

    expect(guide.banner, 'Over 150 m rechtsaf · Bstraat');
  });

  test('zonder lus staat de spraak uit en zegt niets', () async {
    final VoiceGuideViewModel guide = VoiceGuideViewModel(
      viewModel: recording,
      voice: voice,
    )..start();
    addTearDown(guide.dispose);

    await recording.start();
    await walk([SquareLoop.at(0, 0), SquareLoop.at(0, 50)]);

    expect(guide.enabled, isFalse);
    expect(guide.banner, isNull);
    expect(voice.spoken, isEmpty);
  });

  test('aangezet zonder lus: start, kilometers en pauze', () async {
    final VoiceGuideViewModel guide = VoiceGuideViewModel(
      viewModel: recording,
      voice: voice,
    )..start();
    addTearDown(guide.dispose);
    guide.toggle();

    await recording.start();
    await walk([for (int y = 0; y <= 1050; y += 50) SquareLoop.at(0, y * 1.0)]);
    recording.pause();
    await settle();
    recording.resume();
    await settle();

    expect(voice.spoken, [
      VoicePhrases.voiceOn,
      VoicePhrases.started,
      '1 kilometer gewandeld.',
      VoicePhrases.paused,
      VoicePhrases.resumed,
    ]);
  });

  test('uitzetten stopt de spraak meteen', () async {
    final VoiceGuideViewModel guide = VoiceGuideViewModel(
      viewModel: recording,
      voice: voice,
      loop: SquareLoop.loop(),
    )..start();
    addTearDown(guide.dispose);

    guide.toggle();
    await recording.start();
    await settle();

    expect(guide.enabled, isFalse);
    expect(voice.stops, 1);
    expect(voice.spoken, isEmpty);
  });
}
