import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_service.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late List<http.Request> requests;

  GroupService serviceWith(http.Response Function(http.Request) answer) {
    requests = [];
    return GroupService(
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

  group('GroupService', () {
    test('fetchGroups stuurt zoektekst en filter', () async {
      final GroupService service = serviceWith(
        (_) => utf8Response(testGroupsJson),
      );

      final List<Group> groups = await service.fetchGroups(
        query: ' chiro ',
        mine: true,
      );

      expect(requests.single.url.path, '/groups');
      expect(requests.single.url.queryParameters, {
        'q': 'chiro',
        'mine': 'true',
      });
      expect(groups.single.name, 'Chiro zondag');
      expect(groups.single.memberCount, 12);
      expect(groups.single.members, isEmpty);
    });

    test('fetchGroup leest de leden, eigenaar eerst', () async {
      final GroupService service = serviceWith(
        (_) => utf8Response(testGroupJson),
      );

      final Group group = await service.fetchGroup('g1');

      expect(requests.single.url.path, '/groups/g1');
      expect(group.members, hasLength(2));
      expect(group.members.first.isOwner, isTrue);
    });

    test(
      'createGroup en updateGroup sturen naam en lege uitleg als null',
      () async {
        final GroupService service = serviceWith(
          (_) => utf8Response(testOwnGroupJson, 201),
        );

        await service.createGroup(name: ' Mijn ploeg ', description: '  ');
        await service.updateGroup(
          'g2',
          name: 'Mijn ploeg',
          description: 'Uitleg',
        );

        expect(requests[0].method, 'POST');
        expect(jsonDecode(requests[0].body), {
          'name': 'Mijn ploeg',
          'description': null,
        });
        expect(requests[1].method, 'PUT');
        expect(requests[1].url.path, '/groups/g2');
        expect(
          (jsonDecode(requests[1].body) as Map<String, dynamic>)['description'],
          'Uitleg',
        );
      },
    );

    test(
      'aansluiten, verlaten en verwijderen gebruiken de juiste paden',
      () async {
        final GroupService service = serviceWith(
          (request) => request.method == 'DELETE'
              ? http.Response('', 204)
              : utf8Response(testGroupJson),
        );

        await service.joinGroup('g1');
        await service.leaveGroup('g1');
        await service.deleteGroup('g1');

        expect(requests.map((r) => '${r.method} ${r.url.path}'), [
          'POST /groups/g1/join',
          'DELETE /groups/g1/members/me',
          'DELETE /groups/g1',
        ]);
      },
    );

    test('naam bezet wordt een ApiException met de melding', () async {
      final GroupService service = serviceWith(
        (_) => utf8Response(
          '{"status":409,"code":"GROUP_NAME_TAKEN",'
          '"message":"Er bestaat al een groep met deze naam"}',
          409,
        ),
      );

      expect(
        () => service.createGroup(name: 'Chiro zondag'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Er bestaat al een groep met deze naam',
          ),
        ),
      );
    });
  });
}
