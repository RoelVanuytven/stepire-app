import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/viewmodels/map_status.dart';
import 'package:stepire_app/viewmodels/map_view_model.dart';

import '../helpers/fake_location_service.dart';
import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  const LatLng olmen = LatLng(51.172, 5.17);

  /// Alle verzoeken naar /map/streets, als bbox.
  late List<String> streetRequests;

  MapViewModel viewModelWith(
    FakeLocationService location, {
    MockClientHandler? handler,
  }) {
    streetRequests = [];
    final MapService service = MapService(
      apiClient: ApiClient(
        baseUrl: 'http://test',
        httpClient: MockClient((request) async {
          if (request.url.path == '/map/streets') {
            streetRequests.add(request.url.queryParameters['bbox']!);
          }
          if (handler != null) {
            return handler(request);
          }
          return request.url.path == '/map/municipalities'
              ? utf8Response(testMunicipalitiesJson)
              : utf8Response(testStreetsJson);
        }),
      ),
    );
    final MapViewModel viewModel = MapViewModel(
      mapService: service,
      locationService: location,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  group('MapViewModel', () {
    test(
      'met toestemming: zoekt de speler en laadt 25 vakken in ringen',
      () async {
        final MapViewModel viewModel = viewModelWith(
          FakeLocationService(position: olmen),
        );

        await viewModel.start();

        expect(viewModel.status, MapStatus.ready);
        expect(viewModel.playerPosition, olmen);
        expect(viewModel.center, olmen);
        expect(streetRequests, hasLength(25));
        // Het eerste verzoek is het vak van de speler zelf.
        expect(streetRequests.first, '5.16800,51.17000,5.18400,51.18000');
        // Dezelfde straat uit meerdere vakken komt maar één keer voor.
        expect(viewModel.streets, hasLength(2));
        expect(viewModel.isLoadingStreets, isFalse);
        expect(viewModel.isEmptyHere, isFalse);
      },
    );

    test(
      'zonder toestemming: toont eerst de uitleg en laadt nog niets',
      () async {
        final FakeLocationService location = FakeLocationService(
          access: LocationAccess.denied,
        );
        final MapViewModel viewModel = viewModelWith(location);

        await viewModel.start();

        expect(viewModel.status, MapStatus.needsPermission);
        expect(location.requestCount, 0);
        expect(streetRequests, isEmpty);
      },
    );

    test(
      'toestaan na de uitleg: vraagt Android en opent rond de speler',
      () async {
        final FakeLocationService location = FakeLocationService(
          access: LocationAccess.denied,
          accessAfterRequest: LocationAccess.granted,
          position: olmen,
        );
        final MapViewModel viewModel = viewModelWith(location);
        await viewModel.start();

        await viewModel.allowLocation();

        expect(location.requestCount, 1);
        expect(viewModel.status, MapStatus.ready);
        expect(viewModel.playerPosition, olmen);
      },
    );

    test('weigeren bij Android: de kaart opent in het thuisgebied', () async {
      final FakeLocationService location = FakeLocationService(
        access: LocationAccess.denied,
      );
      final MapViewModel viewModel = viewModelWith(location);
      await viewModel.start();

      await viewModel.allowLocation();

      expect(viewModel.status, MapStatus.ready);
      expect(viewModel.playerPosition, isNull);
      // Niet de eerste gemeente van België op naam (0.17.0).
      expect(viewModel.center, MapConfig.fallbackCenter);
    });

    test('verder zonder locatie: Android wordt niets gevraagd', () async {
      final FakeLocationService location = FakeLocationService(
        access: LocationAccess.deniedForever,
      );
      final MapViewModel viewModel = viewModelWith(location);
      await viewModel.start();

      await viewModel.continueWithoutLocation();

      expect(location.requestCount, 0);
      expect(viewModel.status, MapStatus.ready);
      expect(viewModel.municipalities, hasLength(2));
    });

    test('gps uit op het toestel: de kaart opent zonder uitleg', () async {
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(access: LocationAccess.serviceOff),
      );

      await viewModel.start();

      expect(viewModel.status, MapStatus.ready);
      expect(viewModel.playerPosition, isNull);
    });

    test('gemeenten ophalen mislukt: fouttoestand met melding', () async {
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(position: olmen),
        handler: (request) async => throw http.ClientException('geen netwerk'),
      );

      await viewModel.start();

      expect(viewModel.status, MapStatus.error);
      expect(viewModel.errorMessage, 'Geen verbinding met de server.');
    });

    test(
      'gemeenten mislukken maar straten lukken: de kaart werkt toch',
      () async {
        final MapViewModel viewModel = viewModelWith(
          FakeLocationService(position: olmen),
          handler: (request) async => request.url.path == '/map/municipalities'
              ? utf8Response('{"status":500,"code":"INTERNAL_ERROR"}', 500)
              : utf8Response(testStreetsJson),
        );

        await viewModel.start();

        expect(viewModel.status, MapStatus.ready);
        expect(viewModel.streets, hasLength(2));
        expect(viewModel.municipalities, isEmpty);
      },
    );

    test('de straten wachten niet op de lijst met gemeenten', () async {
      final Completer<http.Response> municipalities = Completer();
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(position: olmen),
        handler: (request) => request.url.path == '/map/municipalities'
            ? municipalities.future
            : Future.value(utf8Response(testStreetsJson)),
      );

      final Future<void> starting = viewModel.start();
      await pumpEventQueue();

      expect(viewModel.status, MapStatus.ready);
      expect(viewModel.streets, hasLength(2));
      expect(streetRequests, hasLength(25));

      municipalities.complete(utf8Response(testMunicipalitiesJson));
      await starting;
      expect(viewModel.municipalities, hasLength(2));
    });

    test(
      'een vak mislukt: de rest laadt en opnieuw proberen vult aan',
      () async {
        bool failOnce = true;
        final MapViewModel viewModel = viewModelWith(
          FakeLocationService(position: olmen),
          handler: (request) async {
            if (request.url.path == '/map/municipalities') {
              return utf8Response(testMunicipalitiesJson);
            }
            if (failOnce) {
              failOnce = false;
              return utf8Response(
                '{"status":500,"code":"INTERNAL_ERROR"}',
                500,
              );
            }
            return utf8Response(testStreetsJson);
          },
        );

        await viewModel.start();

        expect(viewModel.status, MapStatus.ready);
        expect(viewModel.hasLoadError, isTrue);
        expect(viewModel.streets, hasLength(2));
        expect(streetRequests, hasLength(25));

        await viewModel.retryStreets();

        expect(viewModel.hasLoadError, isFalse);
        // Enkel het ene mislukte vak is opnieuw gevraagd.
        expect(streetRequests, hasLength(26));
      },
    );

    test('geen straten in de buurt: de kaart is hier leeg', () async {
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(position: const LatLng(50.85, 4.35)),
        handler: (request) async => request.url.path == '/map/municipalities'
            ? utf8Response(testMunicipalitiesJson)
            : utf8Response('[]'),
      );

      await viewModel.start();

      expect(viewModel.isEmptyHere, isTrue);
    });

    test(
      'de kaart verslepen naar een ander vak laadt enkel nieuwe vakken',
      () async {
        final MapViewModel viewModel = viewModelWith(
          FakeLocationService(position: olmen),
        );
        await viewModel.start();

        // Binnen hetzelfde vak: niets nieuws.
        viewModel.onMapMoved(const LatLng(51.175, 5.175));
        await pumpEventQueue();
        expect(streetRequests, hasLength(25));

        // Eén vak naar het oosten: enkel de nieuwe kolom van 5 vakken.
        viewModel.onMapMoved(const LatLng(51.172, 5.19));
        await pumpEventQueue();
        expect(streetRequests, hasLength(30));
      },
    );

    test('de speler wandelt: zijn plaats op de kaart volgt', () async {
      final FakeLocationService location = FakeLocationService(position: olmen);
      final MapViewModel viewModel = viewModelWith(location);
      await viewModel.start();
      int notifications = 0;
      viewModel.addListener(() => notifications++);

      location.moveTo(const LatLng(51.173, 5.171));
      await pumpEventQueue();

      expect(viewModel.playerPosition, const LatLng(51.173, 5.171));
      expect(notifications, 1);
    });

    test('districtName zoekt de naam van een deelgemeente', () async {
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(position: olmen),
      );
      await viewModel.start();

      expect(viewModel.districtName('balen-olmen'), 'Olmen');
      expect(viewModel.districtName('bestaat-niet'), isNull);
    });

    test('na een wandeling worden alle straten opnieuw geladen', () async {
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(position: olmen),
      );
      await viewModel.start();
      expect(streetRequests, hasLength(25));

      await viewModel.reloadStreets();

      expect(streetRequests, hasLength(50));
      expect(viewModel.streets, hasLength(2));
    });
    test(
      'kaart nog niet volledig: melding en het vak wordt opnieuw gevraagd',
      () async {
        final MapViewModel viewModel = viewModelWith(
          FakeLocationService(position: olmen),
          handler: (request) async {
            if (request.url.path == '/map/municipalities') {
              return utf8Response(testMunicipalitiesJson);
            }
            return utf8Response(testStreetsJson, 200, const {
              'x-map-complete': 'false',
            });
          },
        );

        await viewModel.start();

        expect(viewModel.isMapStillLoading, isTrue);
        expect(viewModel.streets, isNotEmpty);
        final int asked = streetRequests.length;
        await viewModel.retryStreets();
        // Onvolledige vakken tellen niet als geladen: ze komen opnieuw.
        expect(streetRequests.length, asked * 2);
      },
    );

    test('zoeken naar een gemeente zonder accenten of hoofdletters', () async {
      final MapViewModel viewModel = viewModelWith(
        FakeLocationService(position: olmen),
      );
      await viewModel.start();

      expect(viewModel.searchMunicipalities('BAL').map((m) => m.name), [
        'Balen',
      ]);
      expect(viewModel.searchMunicipalities(''), hasLength(2));
    });
  });
}
