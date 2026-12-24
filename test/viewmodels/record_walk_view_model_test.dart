import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/group_walk_pinger.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  final DateTime start = DateTime.utc(2026, 12, 14, 17);
  late DateTime now;
  late List<http.Request> requests;
  late bool isOffline;
  bool brokenAnswer = false;

  RecordWalkViewModel viewModelWith(FakeLocationService location) {
    now = start;
    requests = [];
    isOffline = false;
    final RecordWalkViewModel vm = RecordWalkViewModel(
      locationService: location,
      now: () => now,
      walkService: WalkService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests.add(request);
            if (isOffline) throw http.ClientException('geen netwerk');
            // Geldige JSON zonder de velden van een wandeling.
            if (brokenAnswer) return http.Response('{"iets":"anders"}', 201);
            return utf8Response(testWalkJson, 201);
          }),
        ),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  GpsPoint point(double lon, int seconds, {double accuracy = 5}) {
    return GpsPoint(
      lat: 51.17,
      lon: lon,
      time: start.add(Duration(seconds: seconds)),
      accuracyMeters: accuracy,
    );
  }

  group('RecordWalkViewModel', () {
    test(
      'een onverwacht antwoord bij het bewaren: opnieuw versturen kan',
      () async {
        final FakeLocationService location = FakeLocationService();
        final RecordWalkViewModel vm = viewModelWith(location);
        brokenAnswer = true;

        await vm.start();
        location.emitTrackPoint(point(5.1700, 0));
        location.emitTrackPoint(point(5.1714, 70));
        await pumpEventQueue();
        await vm.stop();

        // Niet blijven hangen op "Bewaren…", en de opname is niet weg.
        expect(vm.status, RecordStatus.error);
        expect(vm.hasUnsavedWalk, isTrue);

        brokenAnswer = false;
        await vm.save();
        expect(vm.status, RecordStatus.saved);
      },
    );

    test(
      'opnemen telt tijd en afstand, stoppen bewaart de wandeling',
      () async {
        final FakeLocationService location = FakeLocationService();
        final RecordWalkViewModel vm = viewModelWith(location);

        await vm.start();
        expect(vm.status, RecordStatus.recording);
        expect(location.isTracking, isTrue);
        location.emitTrackPoint(point(5.1700, 0));
        location.emitTrackPoint(point(5.1714, 70));
        await pumpEventQueue();
        now = start.add(const Duration(seconds: 70));

        expect(vm.track, hasLength(2));
        expect(vm.distanceMeters, closeTo(97, 2));
        expect(vm.elapsed, const Duration(seconds: 70));

        await vm.stop();

        expect(location.isTracking, isFalse);
        expect(vm.status, RecordStatus.saved);
        expect(vm.savedWalk!.points, 184);
        final Map<String, dynamic> body =
            jsonDecode(requests.single.body) as Map<String, dynamic>;
        expect(body['points'], hasLength(2));
        expect(body['endedAt'], '2026-12-14T17:01:10.000Z');
      },
    );

    test(
      'onnauwkeurige punten gaan mee naar de server maar niet in de afstand',
      () async {
        final FakeLocationService location = FakeLocationService();
        final RecordWalkViewModel vm = viewModelWith(location);
        await vm.start();

        location.emitTrackPoint(point(5.1700, 0));
        location.emitTrackPoint(point(5.1800, 10, accuracy: 80));
        await pumpEventQueue();

        expect(vm.track, hasLength(1));
        expect(vm.distanceMeters, 0);
        expect(vm.pointCount, 2);
      },
    );

    test('gsm gaf onderweg geen plaats: die meters tellen niet mee', () async {
      final FakeLocationService location = FakeLocationService();
      final RecordWalkViewModel vm = viewModelWith(location);

      await vm.start();
      location.emitTrackPoint(point(5.1700, 0));
      location.emitTrackPoint(point(5.1707, 35));
      // 20 minuten niets (scherm uit), dan 150 m verder.
      location.emitTrackPoint(point(5.17285, 1235));
      await pumpEventQueue();

      expect(vm.missedMeters, closeTo(150, 3));
      expect(vm.distanceMeters, closeTo(49, 2));
    });

    test('even geen GPS: melding, maar de opname loopt door', () async {
      final FakeLocationService location = FakeLocationService();
      final RecordWalkViewModel vm = viewModelWith(location);
      await vm.start();
      location.emitTrackPoint(point(5.1700, 0));
      location.emitTrackError();
      await pumpEventQueue();

      expect(vm.status, RecordStatus.recording);
      expect(vm.errorMessage, RecordWalkViewModel.gpsWarning);
      expect(location.isTracking, isTrue);

      location.emitTrackPoint(point(5.1714, 70));
      await pumpEventQueue();
      expect(vm.errorMessage, isNull);

      await vm.stop();
      expect(vm.status, RecordStatus.saved);
    });

    test('zonder toestemming: Android vragen, bij nee een melding', () async {
      final FakeLocationService location = FakeLocationService(
        access: LocationAccess.denied,
      );
      final RecordWalkViewModel vm = viewModelWith(location);

      await vm.start();

      expect(location.requestCount, 1);
      expect(vm.status, RecordStatus.error);
      expect(vm.errorMessage, contains('locatie'));
      expect(location.isTracking, isFalse);
    });

    test('te kort: niets versturen', () async {
      final FakeLocationService location = FakeLocationService();
      final RecordWalkViewModel vm = viewModelWith(location);
      await vm.start();
      location.emitTrackPoint(point(5.1700, 0));
      await pumpEventQueue();

      await vm.stop();

      expect(vm.status, RecordStatus.error);
      expect(vm.errorMessage, startsWith('Te kort'));
      expect(requests, isEmpty);
    });

    test(
      'geen netwerk bij bewaren: de wandeling blijft, opnieuw versturen lukt',
      () async {
        final FakeLocationService location = FakeLocationService();
        final RecordWalkViewModel vm = viewModelWith(location);
        await vm.start();
        location.emitTrackPoint(point(5.1700, 0));
        location.emitTrackPoint(point(5.1710, 50));
        await pumpEventQueue();
        isOffline = true;

        await vm.stop();

        expect(vm.status, RecordStatus.error);
        expect(vm.hasUnsavedWalk, isTrue);

        isOffline = false;
        await vm.save();

        expect(vm.status, RecordStatus.saved);
        expect(vm.hasUnsavedWalk, isFalse);
        expect(requests, hasLength(2));
      },
    );

    test(
      'pauzeren zet GPS en tijd stil; hervatten telt de sprong niet',
      () async {
        final FakeLocationService location = FakeLocationService();
        final RecordWalkViewModel vm = viewModelWith(location);

        await vm.start();
        location.emitTrackPoint(point(5.1700, 0));
        location.emitTrackPoint(point(5.1714, 60));
        await pumpEventQueue();
        now = start.add(const Duration(seconds: 60));
        vm.pause();
        expect(vm.status, RecordStatus.paused);
        expect(location.isTracking, isFalse);
        now = start.add(const Duration(minutes: 10));
        expect(vm.elapsed, const Duration(seconds: 60));

        vm.resume();
        expect(vm.status, RecordStatus.recording);
        location.emitTrackPoint(point(5.1800, 600));
        location.emitTrackPoint(point(5.1814, 660));
        await pumpEventQueue();
        now = start.add(const Duration(minutes: 11));

        expect(vm.distanceMeters, closeTo(194, 4));
        expect(vm.elapsed, const Duration(seconds: 120));
        await vm.stop();
        expect(vm.status, RecordStatus.saved);
      },
    );

    test('groepswandeling: plaats doorgeven en de id meesturen', () async {
      final FakeLocationService location = FakeLocationService();
      now = start;
      requests = [];
      isOffline = false;
      final RecordWalkViewModel vm = RecordWalkViewModel(
        locationService: location,
        now: () => now,
        walkService: WalkService(
          apiClient: ApiClient(
            baseUrl: 'http://test',
            httpClient: MockClient((request) async {
              requests.add(request);
              return request.url.path == '/walks'
                  ? utf8Response(testWalkJson, 201)
                  : http.Response('', 204);
            }),
          ),
        ),
        groupPinger: GroupWalkPinger(
          groupWalkService: GroupWalkService(
            apiClient: ApiClient(
              baseUrl: 'http://test',
              httpClient: MockClient((request) async {
                requests.add(request);
                return http.Response('', 204);
              }),
            ),
          ),
          groupWalkId: 'gw-1',
          now: () => now,
        ),
      );
      addTearDown(vm.dispose);

      await vm.start();
      location.emitTrackPoint(point(5.1700, 0));
      location.emitTrackPoint(point(5.1714, 70));
      await pumpEventQueue();
      await vm.stop();

      expect(
        requests.where((r) => r.url.path == '/group-walks/gw-1/ping'),
        hasLength(1),
      );
      final http.Request saved = requests.lastWhere(
        (r) => r.url.path == '/walks',
      );
      expect(jsonDecode(saved.body)['groupWalkId'], 'gw-1');
    });
  });
}
