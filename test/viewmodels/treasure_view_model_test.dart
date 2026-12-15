import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/treasure_service.dart';
import 'package:stepire_app/viewmodels/treasure_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  const LatLng wezel = LatLng(51.2105, 5.2201);
  late int requests;
  late http.Response Function() answer;
  late DateTime now;

  TreasureViewModel viewModel() {
    requests = 0;
    answer = () => utf8Response(testTreasureJson);
    now = DateTime(2026, 12, 15, 9);
    final TreasureViewModel vm = TreasureViewModel(
      now: () => now,
      treasureService: TreasureService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests++;
            return answer();
          }),
        ),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  group('TreasureViewModel', () {
    test('vraagt de kist één keer per dag', () async {
      final TreasureViewModel vm = viewModel();

      await vm.update(wezel);
      await vm.update(const LatLng(51.211, 5.221));
      now = DateTime(2026, 12, 16, 8);
      await vm.update(wezel);

      expect(requests, 2);
      expect(vm.visible?.streetName, 'Molenweg');
      expect(vm.visible?.position, const LatLng(51.172, 5.173));
    });

    test('een gevonden kist verdwijnt van de kaart na herladen', () async {
      final TreasureViewModel vm = viewModel();
      await vm.update(wezel);

      answer = () => utf8Response(
        testTreasureJson.replaceFirst('"found":false', '"found":true'),
      );
      await vm.reload();

      expect(vm.treasure?.found, isTrue);
      expect(vm.visible, isNull);
    });

    test('geen nieuwe straat in de buurt (204): geen kist', () async {
      final TreasureViewModel vm = viewModel();
      answer = () => http.Response('', 204);

      await vm.update(wezel);

      expect(vm.visible, isNull);
    });
  });
}
