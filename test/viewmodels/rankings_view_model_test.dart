import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/ranking_service.dart';
import 'package:stepire_app/viewmodels/rankings_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

/// De Kerkstraat in Olmen, zoals de kaart ze kent.
const Street kerkstraat = Street(
  streetId: 'balen-olmen-kerkstraat',
  name: 'Kerkstraat',
  districtId: 'balen-olmen',
  lengthMeters: 340,
  lines: [
    [LatLng(51.17, 5.17), LatLng(51.171, 5.171)],
  ],
);

void main() {
  late List<Uri> rankingRequests;

  RankingsViewModel viewModel({
    Street? street,
    bool mapFails = false,
    String ranking = testRankingJson,
  }) {
    rankingRequests = [];
    final ApiClient apiClient = ApiClient(
      baseUrl: 'http://test',
      tokenProvider: () async => 'het-token',
      httpClient: MockClient((request) async {
        if (request.url.path == '/map/municipalities') {
          return mapFails
              ? http.Response('{"status":503,"code":"X","message":"weg"}', 503)
              : utf8Response(testMunicipalitiesJson);
        }
        rankingRequests.add(request.url);
        return utf8Response(ranking);
      }),
    );
    return RankingsViewModel(
      rankingService: RankingService(apiClient: apiClient),
      mapService: MapService(apiClient: apiClient),
      street: street,
    );
  }

  group('RankingsViewModel', () {
    test('start kiest de eerste gemeente en deelgemeente', () async {
      // Arrange
      final RankingsViewModel vm = viewModel();

      // Act
      await vm.start();

      // Assert
      expect(vm.level, RankingLevel.district);
      expect(vm.municipality!.municipalityId, 'balen');
      expect(vm.district!.districtId, 'balen-balen');
      expect(rankingRequests.single.path, '/rankings/district/balen-balen');
      expect(vm.entries, hasLength(2));
      expect(vm.isLoading, isFalse);
    });

    test('met een straat: niveau straat en haar deelgemeente', () async {
      final RankingsViewModel vm = viewModel(street: kerkstraat);

      await vm.start();

      expect(vm.level, RankingLevel.street);
      expect(vm.district!.districtId, 'balen-olmen');
      expect(
        rankingRequests.single.path,
        '/rankings/street/balen-olmen-kerkstraat',
      );
    });

    test('niveau, type en gebied wisselen laadt opnieuw', () async {
      final RankingsViewModel vm = viewModel();
      await vm.start();

      await vm.changeType(RankingType.points);
      await vm.selectMunicipality(vm.municipalities.last);
      await vm.changeLevel(RankingLevel.municipality);

      expect(rankingRequests[1].queryParameters['type'], 'points');
      expect(rankingRequests[2].path, '/rankings/district/mol-mol');
      expect(rankingRequests[3].path, '/rankings/municipality/mol');
    });

    test('niveau straat zonder straat vraagt niets op', () async {
      final RankingsViewModel vm = viewModel();
      await vm.start();

      await vm.changeLevel(RankingLevel.street);

      expect(vm.needsStreet, isTrue);
      expect(vm.isEmpty, isFalse);
      expect(rankingRequests, hasLength(1));
    });

    test('zoeken wacht tot de speler stopt met typen', () async {
      final RankingsViewModel vm = viewModel(ranking: '[]');
      await vm.start();

      vm.search('n');
      vm.search('niemand');
      await Future<void>.delayed(
        RankingsViewModel.searchDelay + const Duration(milliseconds: 50),
      );

      expect(rankingRequests, hasLength(2));
      expect(rankingRequests.last.queryParameters['q'], 'niemand');
      expect(vm.isEmpty, isTrue);
      expect(vm.isSearching, isTrue);
    });

    test(
      'gemeenten niet bereikbaar geeft een fout en opnieuw proberen',
      () async {
        final RankingsViewModel vm = viewModel(mapFails: true);

        await vm.start();

        expect(vm.errorMessage, isNotNull);
        expect(rankingRequests, isEmpty);
      },
    );
  });
}
