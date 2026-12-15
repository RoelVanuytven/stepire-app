import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/loop_goal.dart';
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

    test('zelf een afstand typen, ook met een komma', () async {
      final LoopPlannerViewModel vm = viewModel();
      await vm.plan(home);

      await vm.submit('3,7');

      expect(requests.last.queryParameters['km'], '3.7');
      expect(vm.valueText, '3,7');
      expect(vm.inputError, isNull);
    });

    test('een afstand buiten 0,5–15 km: melding, geen nieuwe vraag', () async {
      final LoopPlannerViewModel vm = viewModel();
      await vm.plan(home);

      await vm.submit('20');
      await vm.submit('abc');

      expect(requests, hasLength(1));
      expect(vm.inputError, 'Kies een afstand tussen 0,5 en 15 km.');
    });

    test('op punten: minPoints in plaats van km', () async {
      final LoopPlannerViewModel vm = viewModel();
      await vm.plan(home);

      await vm.changeGoal(LoopGoal.points);
      await vm.submit('750');

      expect(requests.last.queryParameters['minPoints'], '750');
      expect(requests.last.queryParameters.containsKey('km'), isFalse);
      // 640 en 410 punten: geen van beide haalt 750.
      expect(vm.noLoopReachesGoal, isTrue);
      expect(vm.reachesGoal(vm.loops.first), isFalse);

      await vm.changePointsGoal(500);
      expect(vm.noLoopReachesGoal, isFalse);
      expect(vm.reachesGoal(vm.loops.first), isTrue);
      expect(vm.reachesGoal(vm.loops.last), isFalse);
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
