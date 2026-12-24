import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/viewmodels/street_tiles_view_model.dart';
import 'package:stepire_app/viewmodels/walk_streets_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late int streetRequests;
  DateTime now = DateTime(2026, 12, 24, 10);

  WalkStreetsViewModel viewModel({bool fail = false}) {
    streetRequests = 0;
    final WalkStreetsViewModel vm = WalkStreetsViewModel(
      now: () => now,
      mapService: MapService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            streetRequests++;
            if (fail) throw http.ClientException('geen netwerk');
            return utf8Response(testStreetsJson);
          }),
        ),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  group('WalkStreetsViewModel', () {
    test('laadt het vak rond je plaats en de 8 vakken eromheen', () async {
      final WalkStreetsViewModel vm = viewModel();

      await vm.loadAround(const LatLng(51.171, 5.171));
      await vm.loadAround(const LatLng(51.171, 5.1712));

      expect(streetRequests, 9);
      expect(vm.streets.map((street) => street.name), [
        'Kerkstraat',
        'Molenweg',
      ]);
    });

    test(
      'een bewaarde wandeling laadt enkel de vakken van het spoor',
      () async {
        final WalkStreetsViewModel vm = viewModel();

        await vm.loadForTrack(const [
          LatLng(51.171, 5.171),
          LatLng(51.171, 5.172),
          LatLng(51.171, 5.173),
        ]);

        expect(streetRequests, 1);
        expect(vm.streets, hasLength(2));
      },
    );

    test('volgt de straat waarin je loopt en telt de meters', () async {
      final WalkStreetsViewModel vm = viewModel();
      await vm.loadAround(const LatLng(51.171, 5.171));

      vm.addPoint(const LatLng(51.171, 5.171));
      vm.addPoint(const LatLng(51.171, 5.172));
      vm.addPoint(const LatLng(51.171, 5.173));

      expect(vm.currentStreet?.name, 'Kerkstraat');
      expect(vm.currentCoveragePercent, 41);
      expect(vm.estimatedPoints(), 14);
      expect(vm.estimatedPoints(1.5), 21);
    });

    test('vanaf 90% van een straat: 25% extra', () async {
      final WalkStreetsViewModel vm = viewModel();
      await vm.loadAround(const LatLng(51.172, 5.173));

      vm.addPoint(const LatLng(51.172, 5.172));
      vm.addPoint(const LatLng(51.172, 5.173));
      vm.addPoint(const LatLng(51.172, 5.174));

      expect(vm.currentStreet?.name, 'Molenweg');
      expect(vm.currentCoveragePercent, 100);
      expect(vm.estimatedPoints(), 17);
    });

    test(
      'na een pauze of een GPS-sprong telt het stuk ertussen niet',
      () async {
        final WalkStreetsViewModel vm = viewModel();
        await vm.loadAround(const LatLng(51.171, 5.171));

        vm.addPoint(const LatLng(51.171, 5.171));
        vm.addPoint(const LatLng(51.171, 5.172), newSegment: true);
        vm.addPoint(const LatLng(51.171, 5.1735));

        expect(vm.estimatedPoints(), 0);
      },
    );

    test('buiten de straten: geen huidige straat', () async {
      final WalkStreetsViewModel vm = viewModel();
      await vm.loadAround(const LatLng(51.171, 5.171));

      vm.addPoint(const LatLng(51.175, 5.171));
      vm.addPoint(const LatLng(51.1755, 5.171));

      expect(vm.currentStreet, isNull);
      expect(vm.currentCoveragePercent, 0);
    });

    test(
      'zonder verbinding blijft het stil en volgt een nieuwe poging',
      () async {
        final WalkStreetsViewModel vm = viewModel(fail: true);

        await vm.loadAround(const LatLng(51.171, 5.171));
        // Meteen daarna (volgend GPS-punt): niet opnieuw alle vakken vragen.
        await vm.loadAround(const LatLng(51.171, 5.171));
        expect(streetRequests, 9);

        now = now.add(StreetTilesViewModel.retryWait);
        await vm.loadAround(const LatLng(51.171, 5.171));

        expect(vm.streets, isEmpty);
        expect(streetRequests, 18);
      },
    );
  });
}
