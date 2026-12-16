import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/local_file_store.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/services/walk_queue.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/offline_view_model.dart';
import 'package:stepire_app/viewmodels/walk_queue_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late Directory dir;
  late LocalFileStore files;
  late List<String> requests;
  late http.Response Function(http.Request request) answer;
  late bool offline;

  ApiClient client() => ApiClient(
    baseUrl: 'http://test',
    httpClient: MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      if (offline) throw http.ClientException('geen netwerk');
      return answer(request);
    }),
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('stepire-test');
    files = LocalFileStore(directory: () async => dir);
    requests = [];
    offline = false;
    answer = (_) => utf8Response(testWalkJson, 201);
  });

  tearDown(() => dir.delete(recursive: true));

  final DateTime start = DateTime.utc(2026, 12, 15, 9);
  List<GpsPoint> points() => [
    GpsPoint(lat: 51.17, lon: 5.170, time: start, accuracyMeters: 5),
    GpsPoint(
      lat: 51.17,
      lon: 5.1714,
      time: start.add(const Duration(seconds: 70)),
      accuracyMeters: 5,
    ),
  ];

  group('Wachtrij', () {
    test('zonder netwerk: in de wachtrij en later verstuurd', () async {
      final WalkQueue queue = WalkQueue(files);
      final WalkService service = WalkService(
        apiClient: client(),
        queue: queue,
      );
      offline = true;

      final Walk walk = await service.createWalk(
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 1)),
        points: points(),
        groupWalkId: 'gw-1',
      );

      expect(walk.isQueued, isTrue);
      expect(walk.distanceMeters, closeTo(97, 2));
      expect(await service.queuedCount(), 1);
      // Na een herstart van de app staat ze er nog (een nieuwe wachtrij).
      expect((await WalkQueue(files).all()).single.groupWalkId, 'gw-1');

      offline = false;
      expect(await service.sendQueued(), 1);
      expect(await service.queuedCount(), 0);
      expect(requests.where((r) => r == 'POST /walks'), hasLength(2));
    });

    test('een geweigerde wandeling gaat uit de wachtrij', () async {
      final WalkQueue queue = WalkQueue(files);
      final WalkService service = WalkService(
        apiClient: client(),
        queue: queue,
      );
      offline = true;
      await service.createWalk(
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 1)),
        points: points(),
      );
      offline = false;
      answer = (_) => http.Response(
        '{"status":400,"code":"INVALID_WALK","message":"Te lang"}',
        400,
      );

      expect(await service.sendQueued(), 0);
      expect(await service.queuedCount(), 0);
    });

    test('zonder wachtrij blijft een netwerkfout een fout', () async {
      final WalkService service = WalkService(apiClient: client());
      offline = true;

      expect(
        () => service.createWalk(
          startedAt: start,
          endedAt: start.add(const Duration(minutes: 1)),
          points: points(),
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('WalkQueueViewModel meldt een geslaagde verzending', () async {
      final WalkQueue queue = WalkQueue(files);
      final WalkService service = WalkService(
        apiClient: client(),
        queue: queue,
      );
      offline = true;
      await service.createWalk(
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 1)),
        points: points(),
      );
      offline = false;
      int sent = 0;
      final WalkQueueViewModel vm = WalkQueueViewModel(
        walkService: service,
        onSent: () => sent++,
      );
      addTearDown(vm.dispose);

      await vm.sendNow();

      expect(sent, 1);
      expect(vm.queuedCount, 0);
    });
  });

  group('Offline kaart', () {
    const GeoBounds olmen = GeoBounds(
      minLon: 5.169,
      minLat: 51.169,
      maxLon: 5.175,
      maxLat: 51.175,
    );

    test('download een gemeente en val erop terug zonder netwerk', () async {
      final OfflineMapStore store = OfflineMapStore(files);
      final MapService service = MapService(
        apiClient: client(),
        offline: store,
      );
      answer = (request) => request.url.path == '/map/municipalities'
          ? utf8Response(testMunicipalitiesJson)
          : utf8Response(testStreetsJson);

      final List<Municipality> municipalities = await service
          .fetchMunicipalities();
      final int count = await service.downloadMunicipality(
        municipalities.first,
      );
      expect(count, 2);
      expect(requests, contains('GET /map/municipalities/balen/streets'));

      offline = true;
      final List<Street> streets = await service.fetchStreets(olmen);
      expect(streets.map((s) => s.name), ['Kerkstraat', 'Molenweg']);
      expect(streets.last.ownerName, 'StapGraaf42');
      expect(await service.fetchMunicipalities(), hasLength(2));
      const GeoBounds far = GeoBounds(
        minLon: 4.0,
        minLat: 50.0,
        maxLon: 4.1,
        maxLat: 50.1,
      );
      expect(await service.fetchStreets(far), isEmpty);
    });

    test('zonder download blijft een netwerkfout een fout', () async {
      final MapService service = MapService(
        apiClient: client(),
        offline: OfflineMapStore(files),
      );
      offline = true;

      expect(() => service.fetchStreets(olmen), throwsA(isA<ApiException>()));
    });

    test('OfflineViewModel downloadt en wist', () async {
      final OfflineMapStore store = OfflineMapStore(files);
      answer = (request) => request.url.path == '/map/municipalities'
          ? utf8Response(testMunicipalitiesJson)
          : utf8Response(testStreetsJson);
      final OfflineViewModel vm = OfflineViewModel(
        mapService: MapService(apiClient: client(), offline: store),
        store: store,
      );
      addTearDown(vm.dispose);

      await vm.load();
      await vm.download(vm.municipalities.last);

      expect(vm.offlineOf('mol')?.streetCount, 2);
      expect(vm.offlineOf('balen'), isNull);
      await vm.remove('mol');
      expect(vm.downloaded, isEmpty);
    });

    test(
      'OfflineViewModel toont gedownloade gemeenten of zoekresultaten',
      () async {
        final OfflineMapStore store = OfflineMapStore(files);
        answer = (request) => request.url.path == '/map/municipalities'
            ? utf8Response(testMunicipalitiesJson)
            : utf8Response(testStreetsJson);
        final OfflineViewModel vm = OfflineViewModel(
          mapService: MapService(apiClient: client(), offline: store),
          store: store,
        );
        addTearDown(vm.dispose);
        await vm.load();

        // Heel België in de lijst: zonder zoektekst enkel wat al op de gsm staat.
        expect(vm.visibleMunicipalities, isEmpty);
        vm.search('mo');
        expect(vm.visibleMunicipalities.map((m) => m.name), ['Mol']);
        await vm.download(vm.visibleMunicipalities.first);
        vm.search('');
        expect(vm.visibleMunicipalities.map((m) => m.name), ['Mol']);
      },
    );
  });

  test('LocalFileStore leest een kapot bestand als leeg', () async {
    await File('${dir.path}/kapot.json').writeAsString('{niet: json');

    expect(await files.readJson('kapot.json'), isNull);
    await files.writeJson('goed.json', {'a': 1});
    expect(jsonEncode(await files.readJson('goed.json')), '{"a":1}');
  });
}
