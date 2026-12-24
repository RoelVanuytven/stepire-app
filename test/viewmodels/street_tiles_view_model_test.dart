import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/street_tile_cache_service.dart';
import 'package:stepire_app/viewmodels/street_tiles_view_model.dart';
import 'package:stepire_app/viewmodels/walk_streets_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  const MapTile olmen = MapTile(323, 5117);
  late int requests;
  late bool offline;
  late bool complete;
  late DateTime now;
  late StreetTileCacheService cache;

  MapService service() => MapService(
    apiClient: ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        requests++;
        if (offline) throw http.ClientException('geen netwerk');
        return utf8Response(testStreetsJson, 200, {
          'X-Map-Complete': '$complete',
        });
      }),
    ),
    tiles: cache,
  );

  StreetTilesViewModel viewModel() {
    final StreetTilesViewModel vm = StreetTilesViewModel(
      mapService: service(),
      now: () => now,
    );
    addTearDown(vm.dispose);
    return vm;
  }

  setUp(() {
    requests = 0;
    offline = false;
    complete = true;
    now = DateTime(2026, 12, 16, 10);
    cache = StreetTileCacheService(now: () => now);
  });

  group('StreetTilesViewModel', () {
    test(
      'zonder netwerk: een mislukt vak pas na een halve minuut opnieuw',
      () async {
        offline = true;
        final StreetTilesViewModel vm = viewModel();

        // Tijdens een opname vraagt elk GPS-punt dezelfde vakken opnieuw.
        await vm.load(const [olmen]);
        await vm.load(const [olmen]);
        await vm.load(const [olmen]);
        expect(requests, 1);
        expect(vm.hasError, isTrue);

        now = now.add(StreetTilesViewModel.retryWait);
        offline = false;
        await vm.load(const [olmen]);
        expect(requests, 2);
        expect(vm.streets, hasLength(2));
      },
    );

    test('Opnieuw proberen door de speler wacht niet', () async {
      offline = true;
      final StreetTilesViewModel vm = viewModel();
      await vm.load(const [olmen]);

      offline = false;
      vm.retryNow();
      await vm.load(const [olmen]);

      expect(requests, 2);
      expect(vm.hasError, isFalse);
    });

    test(
      'een onvolledig vak wordt niet bij elk GPS-punt opnieuw gevraagd',
      () async {
        complete = false;
        final StreetTilesViewModel vm = viewModel();

        await vm.load(const [olmen]);
        await vm.load(const [olmen]);
        expect(requests, 1);

        now = now.add(StreetTilesViewModel.retryWait);
        complete = true;
        await vm.load(const [olmen]);
        expect(requests, 2);
        expect(vm.hasIncompleteTiles, isFalse);
      },
    );

    test('een vers bewaard vak komt meteen, zonder nieuw verzoek', () async {
      await viewModel().load(const [olmen]);
      expect(requests, 1);

      final StreetTilesViewModel second = viewModel();
      await second.load(const [olmen]);

      expect(requests, 1);
      expect(second.streets, hasLength(2));
      expect(second.isLoaded(olmen), isTrue);
    });

    test('een ouder vak verschijnt meteen en wordt stil ververst', () async {
      await viewModel().load(const [olmen]);
      now = now.add(const Duration(minutes: 5));

      final StreetTilesViewModel second = viewModel();
      final List<int> seen = [];
      second.addListener(() => seen.add(second.streets.length));
      await second.load(const [olmen]);

      expect(requests, 2);
      // De straten waren er al vóór het nieuwe antwoord.
      expect(seen.where((count) => count == 2), isNotEmpty);
      expect(seen.first, 0);
      expect(seen[1], 2);
    });

    test('zonder netwerk met een bewaard vak: geen foutmelding', () async {
      await viewModel().load(const [olmen]);
      now = now.add(const Duration(minutes: 5));
      offline = true;

      final StreetTilesViewModel second = viewModel();
      await second.load(const [olmen]);

      expect(second.streets, hasLength(2));
      expect(second.hasError, isFalse);
      // Wel later opnieuw proberen.
      expect(second.isLoaded(olmen), isFalse);
    });

    test('zonder netwerk en zonder bewaard vak: foutmelding', () async {
      offline = true;
      final StreetTilesViewModel vm = viewModel();

      await vm.load(const [olmen]);

      expect(vm.hasError, isTrue);
      expect(vm.errorMessage, isNotNull);
    });

    test('een onvolledig vak wordt niet bewaard en opnieuw gevraagd', () async {
      complete = false;
      final StreetTilesViewModel vm = viewModel();

      await vm.load(const [olmen]);
      now = now.add(StreetTilesViewModel.retryWait);
      await vm.load(const [olmen]);

      expect(requests, 2);
      expect(vm.hasIncompleteTiles, isTrue);
      expect(cache.length, 0);
    });

    test(
      'een wandeling openen na de kaart: de straten staan er meteen',
      () async {
        // De kaart laadde het vak al.
        await viewModel().load(const [olmen]);

        final WalkStreetsViewModel walk = WalkStreetsViewModel(
          mapService: service(),
        );
        addTearDown(walk.dispose);
        final Future<void> loading = walk.loadForTrack(const [
          LatLng(51.171, 5.171),
          LatLng(51.171, 5.173),
        ]);

        expect(walk.streets, hasLength(2));
        await loading;
        expect(requests, 1);
        expect(walk.isLoading, isFalse);
      },
    );
  });
}
