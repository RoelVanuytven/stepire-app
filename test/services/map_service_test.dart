import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  const GeoBounds bounds = GeoBounds(
    minLon: 5.168,
    minLat: 51.17,
    maxLon: 5.184,
    maxLat: 51.18,
  );

  MapService serviceWith(MockClientHandler handler) {
    return MapService(
      apiClient: ApiClient(
        httpClient: MockClient(handler),
        baseUrl: 'http://test',
        tokenProvider: () async => 'het-token',
      ),
    );
  }

  group('MapService', () {
    test(
      'fetchMunicipalities vraagt /map/municipalities met het token',
      () async {
        // Arrange
        late http.Request seen;
        final MapService service = serviceWith((request) async {
          seen = request;
          return utf8Response(testMunicipalitiesJson);
        });

        // Act
        final List<Municipality> result = await service.fetchMunicipalities();

        // Assert
        expect(seen.url.path, '/map/municipalities');
        expect(seen.headers['Authorization'], 'Bearer het-token');
        expect(result.map((municipality) => municipality.name), [
          'Balen',
          'Mol',
        ]);
      },
    );

    test('fetchStreets stuurt het gebied mee als bbox', () async {
      late http.Request seen;
      final MapService service = serviceWith((request) async {
        seen = request;
        return utf8Response(testStreetsJson);
      });

      final List<Street> result = await service.fetchStreets(bounds);

      expect(seen.url.path, '/map/streets');
      expect(
        seen.url.queryParameters['bbox'],
        '5.16800,51.17000,5.18400,51.18000',
      );
      expect(result, hasLength(2));
      expect(result.first.name, 'Kerkstraat');
    });

    test('een lege lijst geeft geen straten', () async {
      final MapService service = serviceWith(
        (request) async => utf8Response('[]'),
      );

      expect(await service.fetchStreets(bounds), isEmpty);
    });

    test('een foutcode van de backend wordt een ApiException', () async {
      final MapService service = serviceWith(
        (request) async => utf8Response(
          '{"status":400,"code":"BBOX_TOO_LARGE",'
          '"message":"Het gevraagde gebied is te groot"}',
          400,
        ),
      );

      expect(
        () => service.fetchStreets(bounds),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'BBOX_TOO_LARGE')
              .having((error) => error.statusCode, 'statusCode', 400),
        ),
      );
    });

    test('een antwoord dat geen lijst is, wordt een ApiException', () async {
      final MapService service = serviceWith(
        (request) async => utf8Response('{"onverwacht":true}'),
      );

      expect(service.fetchMunicipalities, throwsA(isA<ApiException>()));
    });

    test('geen verbinding wordt een netwerkfout', () async {
      final MapService service = serviceWith(
        (request) async => throw http.ClientException('geen netwerk'),
      );

      expect(
        service.fetchMunicipalities,
        throwsA(
          isA<ApiException>().having(
            (error) => error.isNetworkError,
            'isNetworkError',
            isTrue,
          ),
        ),
      );
    });
    test('fetchStreetsWithCoverage leest X-Map-Complete', () async {
      final MapService service = serviceWith(
        (request) async => utf8Response(testStreetsJson, 200, const {
          'X-Map-Complete': 'false',
        }),
      );

      final result = await service.fetchStreetsWithCoverage(
        const GeoBounds(minLon: 5.1, minLat: 51.1, maxLon: 5.2, maxLat: 51.2),
      );

      expect(result.streets, hasLength(2));
      expect(result.complete, isFalse);
    });

    test('zonder header telt het gebied als volledig', () async {
      final MapService service = serviceWith(
        (request) async => utf8Response('[]'),
      );

      final result = await service.fetchStreetsWithCoverage(
        const GeoBounds(minLon: 5.1, minLat: 51.1, maxLon: 5.2, maxLat: 51.2),
      );

      expect(result.complete, isTrue);
    });
  });
}
