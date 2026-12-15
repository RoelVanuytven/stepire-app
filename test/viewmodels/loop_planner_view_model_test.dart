import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/viewmodels/loop_planner_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  const LatLng home = LatLng(51.2105, 5.2201);
  late List<Uri> requests;
  late bool fail;

  LoopPlannerViewModel viewModel() {
    requests = [];
    fail = false;
    final LoopPlannerViewModel vm = LoopPlannerViewModel(
      mapService: MapService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests.add(request.url);
            if (fail) throw http.ClientException('geen netwerk');
            return utf8Response(testLoopsJson);
          }),
        ),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  group('LoopPlannerViewModel', () {
    test('berekent lussen rond je plaats', () async {
      final LoopPlannerViewModel vm = viewModel();

      await vm.plan(home);

      expect(requests.single.path, '/map/loops');
      expect(requests.single.queryParameters, {
        'lat': '51.21050',
        'lon': '5.22010',
        'km': '4',
      });
      expect(vm.loops, hasLength(2));
      expect(vm.loops.first.expectedPoints, 640);
      expect(vm.loops.first.line.first, vm.loops.first.line.last);
    });

    test('een andere lengte rekent opnieuw; kiezen en weghalen', () async {
      final LoopPlannerViewModel vm = viewModel();
      await vm.plan(home);

      await vm.changeLength(6);
      vm.select(vm.loops.last);

      expect(requests.last.queryParameters['km'], '6');
      expect(vm.selected?.loopId, 2);
      vm.clear();
      expect(vm.selected, isNull);
    });

    test('fout: melding', () async {
      final LoopPlannerViewModel vm = viewModel();
      fail = true;

      await vm.plan(home);

      expect(vm.errorMessage, 'Geen verbinding met de server.');
      expect(vm.loops, isEmpty);
    });
  });
}
