import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street_tile.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/local_file_store.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/services/street_tile_cache_service.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

/// ETag en 304 (sinds 0.18.0): de app vraagt enkel of er iets veranderd is.
void main() {
  const MapTile olmen = MapTile(323, 5117);
  const String etag = '"abc123-gzip"';
  late Directory dir;
  late LocalFileStore files;
  late DateTime now;
  late List<String?> sentEtags;
  late bool changed;

  ApiClient client() => ApiClient(
    baseUrl: 'http://test',
    httpClient: MockClient((request) async {
      final String? ifNoneMatch = request.headers['If-None-Match'];
      sentEtags.add(ifNoneMatch);
      if (ifNoneMatch == etag && !changed) {
        return http.Response('', 304, headers: {'x-map-complete': 'true'});
      }
      final String body = request.url.path == '/map/municipalities'
          ? testMunicipalitiesJson
          : testStreetsJson;
      return utf8Response(body, 200, {'ETag': etag, 'X-Map-Complete': 'true'});
    }),
  );

  StreetTileCacheService cache() =>
      StreetTileCacheService(files: files, now: () => now);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('stepire-etag');
    files = LocalFileStore(directory: () async => dir);
    now = DateTime(2026, 12, 16, 11);
    sentEtags = [];
    changed = false;
  });

  // Een vak wordt op de achtergrond geschreven; even wachten als de map
  // daardoor nog niet leeg is.
  tearDown(() async {
    for (int attempt = 0; attempt < 10; attempt++) {
      try {
        await dir.delete(recursive: true);
        return;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  group('ETag', () {
    test('ApiClient: 304 geeft geen inhoud en geen fout', () async {
      final answer = await client().getListIfChanged(
        '/map/streets',
        etag: etag,
      );

      expect(sentEtags, [etag]);
      expect(answer.body, isNull);
    });

    test('een vak verversen: 304 houdt de straten en is weer vers', () async {
      final StreetTileCacheService tiles = cache();
      final MapService service = MapService(apiClient: client(), tiles: tiles);

      final first = await service.fetchTile(olmen);
      expect(first.tile.etag, etag);
      now = now.add(const Duration(minutes: 5));
      expect(tiles.isFresh(tiles.get(olmen)!), isFalse);

      final second = await service.fetchTile(olmen);

      expect(sentEtags, [null, etag]);
      expect(second.tile.streets, hasLength(2));
      expect(second.complete, isTrue);
      expect(tiles.isFresh(tiles.get(olmen)!), isTrue);
    });

    test('iets veranderd: de nieuwe straten komen gewoon binnen', () async {
      final MapService service = MapService(
        apiClient: client(),
        tiles: cache(),
      );
      await service.fetchTile(olmen);
      changed = true;

      final second = await service.fetchTile(olmen);

      expect(sentEtags, [null, etag]);
      expect(second.tile.json, isNotEmpty);
    });

    test('de ETag blijft bewaard op de gsm, ook na een herstart', () async {
      final StreetTileCacheService first = cache();
      await MapService(apiClient: client(), tiles: first).fetchTile(olmen);
      await first.flush();

      final StreetTileCacheService afterRestart = cache();
      final StreetTile? stored = await afterRestart.load(olmen);
      await MapService(
        apiClient: client(),
        tiles: afterRestart,
      ).fetchTile(olmen);
      await afterRestart.flush();
      await afterRestart.removeOldTiles();

      expect(stored?.etag, etag);
      expect(sentEtags.last, etag);
    });

    test('gemeenten: met een bewaarde lijst enkel nog 304', () async {
      final OfflineMapStore store = OfflineMapStore(files);
      final MapService service = MapService(
        apiClient: client(),
        offline: store,
      );

      final firstList = await service.fetchMunicipalities();
      final secondList = await service.fetchMunicipalities();

      expect(sentEtags, [null, etag]);
      expect(firstList, hasLength(2));
      expect(secondList.map((m) => m.municipalityId), [
        for (final municipality in firstList) municipality.municipalityId,
      ]);
    });
  });
}
