import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/weather_bonus.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/weather_service.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';

import '../helpers/test_app.dart';

void main() {
  const LatLng wezel = LatLng(51.2105, 5.2201);
  late List<Uri> requests;
  late bool fail;
  late DateTime now;

  WeatherNowViewModel viewModel() {
    requests = [];
    fail = false;
    now = DateTime.utc(2026, 12, 15, 9);
    final WeatherNowViewModel vm = WeatherNowViewModel(
      now: () => now,
      weatherService: WeatherService(
        apiClient: ApiClient(
          baseUrl: 'http://test',
          httpClient: MockClient((request) async {
            requests.add(request.url);
            if (fail) throw http.ClientException('geen netwerk');
            return utf8Response(
              '{"bonus":"RAIN","multiplier":1.5,"raining":true,'
              '"temperatureCelsius":4.2,"source":"LibreWXR + MET Norway"}',
            );
          }),
        ),
      ),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  group('WeatherNowViewModel', () {
    test('vraagt het weer op je plaats', () async {
      final WeatherNowViewModel vm = viewModel();

      await vm.update(wezel);

      expect(requests.single.path, '/weather/bonus');
      expect(requests.single.queryParameters, {
        'lat': '51.21050',
        'lon': '5.22010',
      });
      expect(vm.weather?.bonus, WeatherBonus.rain);
      expect(vm.weather?.temperatureCelsius, 4.2);
    });

    test('hoogstens om de 10 minuten opnieuw', () async {
      final WeatherNowViewModel vm = viewModel();

      await vm.update(wezel);
      now = now.add(const Duration(minutes: 9));
      await vm.update(wezel);
      now = now.add(const Duration(minutes: 2));
      await vm.update(wezel);

      expect(requests, hasLength(2));
    });

    test('na een fout volgt bij het volgende punt een nieuwe poging', () async {
      final WeatherNowViewModel vm = viewModel();
      fail = true;

      await vm.update(wezel);
      fail = false;
      await vm.update(wezel);

      expect(requests, hasLength(2));
      expect(vm.weather?.bonus, WeatherBonus.rain);
    });
  });
}
