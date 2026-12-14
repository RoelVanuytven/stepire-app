import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/walk_sort.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/walks_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  late List<http.Request> requests;

  WalksViewModel viewModelWith(http.Response Function(http.Request) answer) {
    requests = [];
    final WalksViewModel viewModel = WalksViewModel(
      walkService: WalkService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests.add(request);
            return answer(request);
          }),
        ),
      ),
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  group('WalksViewModel', () {
    test('load vult de lijst', () async {
      final WalksViewModel vm = viewModelWith(
        (_) => utf8Response(testWalksJson),
      );

      await vm.load();

      expect(vm.isLoading, isFalse);
      expect(vm.walks, hasLength(2));
      expect(vm.isEmpty, isFalse);
    });

    test('een lege lijst zonder zoektekst is "nog geen wandelingen"', () async {
      final WalksViewModel vm = viewModelWith((_) => utf8Response('[]'));

      await vm.load();

      expect(vm.isEmpty, isTrue);
      expect(vm.isSearching, isFalse);
    });

    test('een fout geeft een melding', () async {
      final WalksViewModel vm = viewModelWith(
        (_) => throw http.ClientException('geen netwerk'),
      );

      await vm.load();

      expect(vm.errorMessage, 'Geen verbinding met de server.');
      expect(vm.isEmpty, isFalse);
    });

    test('zoeken wacht tot de speler stopt met typen', () async {
      final WalksViewModel vm = viewModelWith((_) => utf8Response('[]'));

      vm.search('a');
      vm.search('av');
      vm.search('avond');
      await Future<void>.delayed(
        WalksViewModel.searchDelay + const Duration(milliseconds: 50),
      );

      expect(requests, hasLength(1));
      expect(requests.single.url.queryParameters['q'], 'avond');
      expect(vm.isSearching, isTrue);
    });

    test('sorteren laadt opnieuw met de nieuwe volgorde', () async {
      final WalksViewModel vm = viewModelWith((_) => utf8Response('[]'));

      await vm.changeSort(WalkSort.points);

      expect(vm.sort, WalkSort.points);
      expect(requests.single.url.queryParameters['sort'], 'points');
    });

    test('verwijderen haalt de wandeling uit de lijst', () async {
      final WalksViewModel vm = viewModelWith(
        (request) => request.method == 'DELETE'
            ? http.Response('', 204)
            : utf8Response(testWalksJson),
      );
      await vm.load();

      await vm.delete('w1');

      expect(vm.walks.map((walk) => walk.walkId), ['w2']);
      expect(requests.last.method, 'DELETE');
    });
  });
}
