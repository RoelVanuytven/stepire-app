import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_android/geolocator_android.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/services/geolocator_location_service.dart';

/// Test met het echte Android-deel van geolocator en een nagemaakt toestel:
/// we kijken wat de app aan Android vraagt.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const EventChannel channel = EventChannel(
    'flutter.baseflow.com/geolocator_updates_android',
  );
  final List<String> calls = [];
  MockStreamHandlerEventSink? device;

  /// Laat verzoeken aan en antwoorden van het toestel aankomen.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  void emit(double lat) => device!.success(<String, Object?>{
    'latitude': lat,
    'longitude': 5.17,
    'timestamp': 1766500000000,
    'accuracy': 5.0,
  });

  setUp(() {
    calls.clear();
    GeolocatorAndroid.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          channel,
          MockStreamHandler.inline(
            onListen: (arguments, events) {
              final Map<Object?, Object?> settings =
                  arguments! as Map<Object?, Object?>;
              calls.add(
                settings['foregroundNotificationConfig'] == null
                    ? 'gewoon'
                    : 'voorgrondservice',
              );
              device = events;
            },
            onCancel: (_) {
              calls.add('stop');
              device = null;
            },
          ),
        );
  });

  test(
    'opname start de voorgrondservice, ook als de kaart al luistert',
    () async {
      final List<LatLng> onMap = [];
      final List<GpsPoint> recorded = [];
      // Elk scherm heeft zijn eigen dienst, zoals in de app.
      final StreamSubscription<LatLng> map = GeolocatorLocationService()
          .positions()
          .listen(onMap.add);
      await settle();
      expect(calls, ['gewoon']);

      final StreamSubscription<GpsPoint> track = GeolocatorLocationService()
          .trackPoints()
          .listen(recorded.add);
      await settle();
      expect(calls, ['gewoon', 'stop', 'voorgrondservice']);

      emit(51.17);
      await settle();
      expect(recorded.single.lat, 51.17);
      expect(onMap.single.latitude, 51.17, reason: 'de kaart volgt mee');

      await track.cancel();
      await settle();
      expect(calls, [
        'gewoon',
        'stop',
        'voorgrondservice',
        'stop',
        'gewoon',
      ], reason: 'na de opname meet de kaart weer gewoon');

      await map.cancel();
      await settle();
      expect(calls.last, 'stop');
    },
  );

  test('de kaart openen tijdens een opname legt de opname niet stil', () async {
    final StreamSubscription<GpsPoint> track = GeolocatorLocationService()
        .trackPoints()
        .listen((_) {});
    await settle();
    final StreamSubscription<LatLng> map = GeolocatorLocationService()
        .positions()
        .listen((_) {});
    await settle();
    await map.cancel();
    await settle();
    expect(calls, ['voorgrondservice']);
    await track.cancel();
    await settle();
  });

  test('pauze en hervatten start de voorgrondservice opnieuw', () async {
    final StreamSubscription<LatLng> map = GeolocatorLocationService()
        .positions()
        .listen((_) {});
    StreamSubscription<GpsPoint> track = GeolocatorLocationService()
        .trackPoints()
        .listen((_) {});
    await settle();
    // Meteen na elkaar, zoals de app doet: zonder te wachten op het stoppen.
    unawaited(track.cancel());
    track = GeolocatorLocationService().trackPoints().listen((_) {});
    await settle();
    expect(calls.last, 'voorgrondservice');
    await track.cancel();
    await map.cancel();
    await settle();
  });
}
