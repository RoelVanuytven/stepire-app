import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/group_service.dart';
import 'package:stepire_app/viewmodels/group_detail_view_model.dart';
import 'package:stepire_app/viewmodels/groups_view_model.dart';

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

  group('GroupsViewModel', () {
    test('laden vult de lijst', () async {
      final GroupsViewModel vm = GroupsViewModel(
        groupService: serviceWith((_) => utf8Response(testGroupsJson)),
      );

      await vm.load();

      expect(vm.groups, hasLength(1));
      expect(vm.isLoading, isFalse);
      expect(vm.isEmpty, isFalse);
    });

    test('filter "mijn groepen" laadt opnieuw met mine=true', () async {
      final GroupsViewModel vm = GroupsViewModel(
        groupService: serviceWith((_) => utf8Response('[]')),
      );

      await vm.changeFilter(onlyMine: true);

      expect(vm.mine, isTrue);
      expect(requests.single.url.queryParameters['mine'], 'true');
      expect(vm.isEmpty, isTrue);
    });

    test('zoeken wacht tot de speler stopt met typen', () async {
      final GroupsViewModel vm = GroupsViewModel(
        groupService: serviceWith((_) => utf8Response('[]')),
      );

      vm.search('ch');
      vm.search('chiro');
      await Future<void>.delayed(
        GroupsViewModel.searchDelay + const Duration(milliseconds: 50),
      );

      expect(requests, hasLength(1));
      expect(requests.single.url.queryParameters['q'], 'chiro');
      expect(vm.isSearching, isTrue);
    });

    test('een fout komt in errorMessage', () async {
      final GroupsViewModel vm = GroupsViewModel(
        groupService: serviceWith(
          (_) => http.Response(
            '{"status":503,"code":"X","message":"Server weg"}',
            503,
          ),
        ),
      );

      await vm.load();

      expect(vm.errorMessage, isNotNull);
      expect(vm.isEmpty, isFalse);
    });
  });

  group('GroupDetailViewModel', () {
    test('aansluiten vervangt de groep door het antwoord', () async {
      final GroupDetailViewModel vm = GroupDetailViewModel(
        groupService: serviceWith(
          (request) => request.url.path.endsWith('/join')
              ? utf8Response(testOwnGroupJson)
              : utf8Response(testGroupJson),
        ),
        groupId: 'g1',
      );
      await vm.load();

      await vm.join();

      expect(vm.group!.isMember, isTrue);
      expect(vm.isBusy, isFalse);
    });

    test('verlaten laadt de groep opnieuw', () async {
      final GroupDetailViewModel vm = GroupDetailViewModel(
        groupService: serviceWith(
          (request) => request.method == 'DELETE'
              ? http.Response('', 204)
              : utf8Response(testGroupJson),
        ),
        groupId: 'g1',
      );
      await vm.load();

      await vm.leave();

      expect(requests.map((r) => '${r.method} ${r.url.path}'), [
        'GET /groups/g1',
        'DELETE /groups/g1/members/me',
        'GET /groups/g1',
      ]);
    });

    test('groep bestaat niet meer: foutmelding', () async {
      final GroupDetailViewModel vm = GroupDetailViewModel(
        groupService: serviceWith(
          (_) => utf8Response(
            '{"status":404,"code":"GROUP_NOT_FOUND","message":"Deze groep bestaat niet"}',
            404,
          ),
        ),
        groupId: 'weg',
      );

      await vm.load();

      expect(vm.group, isNull);
      expect(vm.errorMessage, 'Deze groep bestaat niet');
    });
  });
}
