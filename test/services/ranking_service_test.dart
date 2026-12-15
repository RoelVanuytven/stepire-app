import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/ranking_service.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late List<http.Request> requests;

  RankingService serviceWith(http.Response Function(http.Request) answer) {
    requests = [];
    return RankingService(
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

  group('RankingService', () {
    test('vraagt niveau, gebied, type en zoektekst op', () async {
      // Arrange
      final RankingService service = serviceWith(
        (_) => utf8Response(testRankingJson),
      );

      // Act
      final List<RankingEntry> entries = await service.fetchRanking(
        level: RankingLevel.district,
        areaId: 'balen-olmen',
        type: RankingType.points,
        query: ' stap ',
      );

      // Assert
      final Uri url = requests.single.url;
      expect(url.path, '/rankings/district/balen-olmen');
      expect(url.queryParameters, {'type': 'points', 'q': 'stap'});
      expect(entries, hasLength(2));
      expect(entries.first.title, 'Baron');
      expect(entries.first.empireMeters, 12400);
      expect(entries.last.isMe, isTrue);
      expect(entries.last.title, isNull);
    });

    test('zonder zoektekst geen q', () async {
      final RankingService service = serviceWith((_) => utf8Response('[]'));

      await service.fetchRanking(
        level: RankingLevel.municipality,
        areaId: 'balen',
      );

      expect(requests.single.url.queryParameters, {'type': 'empire'});
    });

    test('een fout van de backend wordt een ApiException', () async {
      final RankingService service = serviceWith(
        (_) => utf8Response(
          '{"status":400,"code":"INVALID_RANKING","message":"Onbekend niveau"}',
          400,
        ),
      );

      expect(
        () => service.fetchRanking(level: RankingLevel.street, areaId: 'x'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
