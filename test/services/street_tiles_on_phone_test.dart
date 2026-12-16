import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street_tile.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/local_file_store.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/services/street_tile_cache_service.dart';
import 'package:stepire_app/viewmodels/map_view_model.dart';
import 'package:stepire_app/viewmodels/street_tiles_view_model.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

/// Vakken en gemeenten die op de gsm bewaard blijven, ook na een herstart.
void main() {
  const MapTile olmen = MapTile(323, 5117);
  late Directory dir;
  late LocalFileStore files;
  late DateTime now;
  late int requests;
  late bool offline;

  StreetTileCacheService cache({int maxStored = 800}) => StreetTileCacheService(
    files: files,
    maxStored: maxStored,
    now: () => now,
  );

  StreetTile tileAt(MapTile tile) => StreetTile.fromServer(
    tile,
    json.decode(testStreetsJson) as List<dynamic>,
    now,
  );

  MapService service(StreetTileCacheService tiles, {OfflineMapStore? store}) =>
      MapService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests++;
            if (offline) throw http.ClientException('geen netwerk');
            return request.url.path == '/map/municipalities'
                ? utf8Response(testMunicipalitiesJson)
                : utf8Response(testStreetsJson);
          }),
        ),
        tiles: tiles,
        offline: store,
      );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('stepire-tiles');
    files = LocalFileStore(directory: () async => dir);
    now = DateTime(2026, 12, 16, 10);
    requests = 0;
    offline = false;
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

  group('vakken op de gsm', () {
    test('na een herstart staat het vak er nog, maar niet meer vers', () async {
      final StreetTileCacheService first = cache();
      first.put(tileAt(olmen));
      await first.flush();

      now = now.add(const Duration(hours: 3));
      final StreetTileCacheService afterRestart = cache();
      final StreetTile? stored = await afterRestart.load(olmen);

      expect(stored, isNotNull);
      expect(stored!.streets.map((street) => street.name), [
        'Kerkstraat',
        'Molenweg',
      ]);
      expect(afterRestart.isFresh(stored), isFalse);
      expect(afterRestart.get(olmen), isNotNull);
    });

    test('ouder dan 30 dagen: niet meer gebruikt', () async {
      final StreetTileCacheService first = cache();
      first.put(tileAt(olmen));
      await first.flush();

      now = now.add(const Duration(days: 31));

      expect(await cache().load(olmen), isNull);
    });

    test('een kapot bestand wordt genegeerd', () async {
      await files.writeJson('tile_323_5117.json', {'streets': 'kapot'});

      expect(await cache().load(olmen), isNull);
    });

    test('te veel bewaarde vakken: de oudste gaan weg bij de start', () async {
      final StreetTileCacheService first = cache();
      for (int x = 1; x <= 3; x++) {
        first.put(tileAt(MapTile(x, 0)));
      }
      await first.flush();
      final File oldest = File('${dir.path}/tile_1_0.json');
      await oldest.setLastModified(DateTime(2026, 12, 1));

      final StreetTileCacheService afterRestart = cache(maxStored: 2);
      await afterRestart.load(olmen);
      await afterRestart.removeOldTiles();

      expect(await oldest.exists(), isFalse);
      expect(await File('${dir.path}/tile_3_0.json').exists(), isTrue);
    });

    test('kaart na een herstart: straten meteen, daarna stil vers', () async {
      final StreetTileCacheService first = cache();
      first.put(tileAt(olmen));
      await first.flush();
      now = now.add(const Duration(hours: 3));

      final StreetTilesViewModel vm = StreetTilesViewModel(
        mapService: service(cache()),
      );
      addTearDown(vm.dispose);
      final List<int> seen = [];
      vm.addListener(() => seen.add(vm.streets.length));
      await vm.load(const [olmen]);

      expect(requests, 1);
      // Al zichtbaar vóór het antwoord van de server.
      expect(seen.indexOf(2), lessThan(seen.length - 1));
      expect(vm.isLoaded(olmen), isTrue);
    });

    test('zonder netwerk na een herstart: de bewaarde straten', () async {
      final StreetTileCacheService first = cache();
      first.put(tileAt(olmen));
      await first.flush();
      offline = true;

      final StreetTilesViewModel vm = StreetTilesViewModel(
        mapService: service(cache()),
      );
      addTearDown(vm.dispose);
      await vm.load(const [olmen]);

      expect(vm.streets, hasLength(2));
      expect(vm.hasError, isFalse);
    });

    test('de kaart toont de bewaarde gemeenten als de server faalt', () async {
      final OfflineMapStore store = OfflineMapStore(files);
      await store.saveMunicipalities(
        json.decode(testMunicipalitiesJson) as List<dynamic>,
      );
      offline = true;
      final MapViewModel vm = MapViewModel(
        mapService: service(cache(), store: store),
        locationService: FakeLocationService(
          position: const LatLng(51.172, 5.17),
        ),
      );
      addTearDown(vm.dispose);

      await vm.start();

      expect(vm.municipalities, hasLength(2));
      expect(vm.searchMunicipalities('bal'), isNotEmpty);
    });
  });
}
