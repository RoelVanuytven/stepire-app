import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/walk_sort.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/walk_service.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late List<http.Request> requests;

  WalkService serviceWith(http.Response Function(http.Request) answer) {
    requests = [];
    return WalkService(
      apiClient: ApiClient(
        baseUrl: 'http://test',
        tokenProvider: () async => 'het-token',
        httpClient: MockClient((request) async {
          requests.add(request);
          return answer(request);
        }),
      ),
    );
  }

  group('WalkService', () {
    test('createWalk stuurt tijden in UTC, de punten en de naam', () async {
      // Arrange
      final WalkService service = serviceWith(
        (_) => utf8Response(testWalkJson, 201),
      );
      final DateTime start = DateTime.utc(2026, 12, 14, 17);

      // Act
      final Walk walk = await service.createWalk(
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 42)),
        name: ' Avondwandeling ',
        points: [
          GpsPoint(lat: 51.17, lon: 5.17, time: start, accuracyMeters: 5),
          GpsPoint(lat: 51.171, lon: 5.171, time: start, accuracyMeters: 5),
        ],
      );

      // Assert
      final http.Request sent = requests.single;
      expect(sent.method, 'POST');
      expect(sent.url.path, '/walks');
      expect(sent.headers['Authorization'], 'Bearer het-token');
      final Map<String, dynamic> body =
          jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['name'], 'Avondwandeling');
      expect(body['startedAt'], '2026-12-14T17:00:00.000Z');
      expect(body['points'], hasLength(2));
      expect(walk.points, 184);
    });

    test('createWalk zonder naam stuurt geen naam mee', () async {
      final WalkService service = serviceWith(
        (_) => utf8Response(testPendingWalkJson, 201),
      );

      await service.createWalk(
        startedAt: DateTime.utc(2026),
        endedAt: DateTime.utc(2026).add(const Duration(minutes: 1)),
        points: const [],
        name: '  ',
      );

      expect(
        (jsonDecode(requests.single.body) as Map).containsKey('name'),
        isFalse,
      );
    });

    test('fetchWalks stuurt zoektekst en sortering mee', () async {
      final WalkService service = serviceWith(
        (_) => utf8Response(testWalksJson),
      );

      final List<Walk> walks = await service.fetchWalks(
        query: ' avond ',
        sort: WalkSort.points,
      );

      expect(requests.single.url.queryParameters, {
        'q': 'avond',
        'sort': 'points',
      });
      expect(walks, hasLength(2));
      expect(walks.last.isPending, isTrue);
    });

    test('fetchWalks zonder zoektekst vraagt enkel de sortering', () async {
      final WalkService service = serviceWith((_) => utf8Response('[]'));

      expect(await service.fetchWalks(), isEmpty);
      expect(requests.single.url.queryParameters, {'sort': 'date'});
    });

    test(
      'updateWalk en deleteWalk gebruiken het pad van de wandeling',
      () async {
        final WalkService service = serviceWith(
          (request) => request.method == 'DELETE'
              ? http.Response('', 204)
              : utf8Response(testWalkJson),
        );

        await service.updateWalk('w1', name: ' Ronde ', note: null);
        await service.deleteWalk('w1');

        expect(requests[0].method, 'PUT');
        expect(requests[0].url.path, '/walks/w1');
        expect(jsonDecode(requests[0].body), {'name': 'Ronde', 'note': null});
        expect(requests[1].method, 'DELETE');
      },
    );

    test('een wandeling van iemand anders geeft de melding van de backend', () {
      final WalkService service = serviceWith(
        (_) => utf8Response(
          '{"status":404,"code":"WALK_NOT_FOUND",'
          '"message":"Deze wandeling bestaat niet"}',
          404,
        ),
      );

      expect(
        () => service.fetchWalk('x'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            'Deze wandeling bestaat niet',
          ),
        ),
      );
    });
  });
}
