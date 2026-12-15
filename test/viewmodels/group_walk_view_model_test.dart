import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/viewmodels/club_ranking_view_model.dart';
import 'package:stepire_app/viewmodels/group_walk_pinger.dart';
import 'package:stepire_app/viewmodels/group_walk_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late List<http.Request> requests;
  late bool fail;

  GroupWalkService service() {
    requests = [];
    fail = false;
    return GroupWalkService(
      apiClient: ApiClient(
        baseUrl: 'http://test',
        httpClient: MockClient((request) async {
          requests.add(request);
          if (fail) {
            return http.Response(
              '{"status":404,"code":"GROUP_WALK_NOT_FOUND",'
              '"message":"Geen lopende groepswandeling gevonden"}',
              404,
            );
          }
          if (request.url.path == '/groups/rankings') {
            return utf8Response(testClubRankingJson);
          }
          if (request.url.path.endsWith('/ping') ||
              request.url.path.endsWith('/end')) {
            return http.Response('', 204);
          }
          return utf8Response(testGroupWalkJson);
        }),
      ),
    );
  }

  group('GroupWalkViewModel', () {
    test('starten met de groep', () async {
      final GroupWalkViewModel vm = GroupWalkViewModel(
        groupWalkService: service(),
      );
      addTearDown(vm.dispose);

      expect(await vm.start('g-1'), isTrue);

      expect(requests.single.url.path, '/groups/g-1/walks');
      expect(vm.walk?.code, 'K7Q2MX');
    });

    test('meedoen met een gescande link stuurt enkel de code', () async {
      final GroupWalkViewModel vm = GroupWalkViewModel(
        groupWalkService: service(),
      );
      addTearDown(vm.dispose);

      expect(await vm.join('stepire://groepswandeling/k7q2mx'), isTrue);

      expect(requests.single.url.path, '/group-walks/join');
      expect(jsonDecode(requests.single.body), {'code': 'K7Q2MX'});
    });

    test('een foute of onbekende code geeft een melding', () async {
      final GroupWalkViewModel vm = GroupWalkViewModel(
        groupWalkService: service(),
      );
      addTearDown(vm.dispose);

      expect(await vm.join('abc'), isFalse);
      expect(vm.errorMessage, 'Een code heeft 6 letters of cijfers.');
      expect(requests, isEmpty);

      fail = true;
      expect(await vm.join('ZZZZZZ'), isFalse);
      expect(vm.errorMessage, 'Geen lopende groepswandeling gevonden');
    });
  });

  test('GroupWalkPinger stuurt hoogstens één plaats per minuut', () async {
    DateTime now = DateTime(2026, 12, 15, 9);
    final GroupWalkPinger pinger = GroupWalkPinger(
      groupWalkService: service(),
      groupWalkId: 'gw-1',
      now: () => now,
    );

    pinger.onPosition(const LatLng(51.21, 5.22));
    now = now.add(const Duration(seconds: 30));
    pinger.onPosition(const LatLng(51.211, 5.22));
    now = now.add(const Duration(seconds: 31));
    pinger.onPosition(const LatLng(51.212, 5.22));
    await pumpEventQueue();

    expect(requests, hasLength(2));
    expect(requests.first.url.path, '/group-walks/gw-1/ping');
    expect(jsonDecode(requests.last.body), {'lat': 51.212, 'lon': 5.22});
  });

  test('ClubRankingViewModel laadt en wisselt naar kaartstand', () async {
    final ClubRankingViewModel vm = ClubRankingViewModel(
      groupWalkService: service(),
    );
    addTearDown(vm.dispose);

    await vm.load();
    await vm.sortByEmpire(true);

    expect(vm.entries, hasLength(2));
    expect(requests.first.url.queryParameters['type'], 'month');
    expect(requests.last.url.queryParameters['type'], 'empire');
  });
}
