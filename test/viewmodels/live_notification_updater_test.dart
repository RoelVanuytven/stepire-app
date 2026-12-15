import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/services/recording_notification_service.dart';
import 'package:stepire_app/viewmodels/live_notification_updater.dart';
import 'package:stepire_app/viewmodels/record_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('de tekst van de melding', () {
    expect(
      LiveNotificationUpdater.textFor(RecordStatus.recording, 2300, 184),
      '2,3 km · ongeveer 184 punten',
    );
    expect(
      LiveNotificationUpdater.textFor(RecordStatus.paused, 2300, null),
      'Gepauzeerd · 2,3 km',
    );
    expect(
      LiveNotificationUpdater.textFor(RecordStatus.saved, 2300, 5),
      isNull,
    );
    expect(LiveNotificationUpdater.textFor(RecordStatus.idle, 0, null), isNull);
  });

  test('de dienst stuurt update en clear naar Android', () async {
    const MethodChannel channel = MethodChannel('stepire/recording-test');
    final List<MethodCall> calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    final RecordingNotificationService service = RecordingNotificationService(
      channel: channel,
      enabled: true,
    );

    await service.show('1,0 km');
    await service.clear();
    await RecordingNotificationService(
      channel: channel,
      enabled: false,
    ).show('x');

    expect(calls.map((call) => call.method), ['update', 'clear']);
    expect((calls.first.arguments as Map)['text'], '1,0 km');
  });
}
