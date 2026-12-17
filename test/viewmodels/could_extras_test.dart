import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/privacy_zone.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/game_service.dart';
import 'package:stepire_app/viewmodels/badges_view_model.dart';
import 'package:stepire_app/viewmodels/radar_view_model.dart';
import 'package:stepire_app/viewmodels/track_point_filter.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  GameService service() => GameService(
    apiClient: ApiClient(
      baseUrl: 'http://test',
      httpClient: MockClient((request) async {
        if (request.url.path == '/badges') return utf8Response(testBadgesJson);
        if (request.url.path == '/weather/radar') {
          return utf8Response(testRadarJson);
        }
        return http.Response('', 204);
      }),
    ),
  );

  test('BadgesViewModel laadt de badges', () async {
    final BadgesViewModel vm = BadgesViewModel(gameService: service());
    addTearDown(vm.dispose);

    await vm.load();

    expect(vm.badges, hasLength(2));
    expect(vm.earnedCount, 1);
    expect(vm.badges.last.progress, 1);
  });

  test('RadarViewModel zet de radar aan en uit', () async {
    final RadarViewModel vm = RadarViewModel(gameService: service());
    addTearDown(vm.dispose);

    await vm.toggle();
    expect(vm.isOn, isTrue);
    expect(vm.radar?.tileUrl, contains('{z}/{x}/{y}'));

    await vm.toggle();
    expect(vm.isOn, isFalse);
  });

  group('TrackPointFilter', () {
    final DateTime start = DateTime.utc(2026, 12, 15, 9);
    GpsPoint point(double lat, double accuracy) =>
        GpsPoint(lat: lat, lon: 5.22, time: start, accuracyMeters: accuracy);

    test('punten in de privacyzone gaan mee, gemerkt als verborgen', () {
      final TrackPointFilter filter = TrackPointFilter(
        zone: const PrivacyZone(center: LatLng(51.21, 5.22)),
      );

      expect(filter.apply(point(51.21, 5)).hidden, isTrue);
      expect(filter.apply(point(51.2115, 5)).hidden, isTrue);
      expect(filter.apply(point(51.213, 5)).hidden, isFalse);
      expect(filter.apply(point(51.21, 5)).toJson()['hidden'], isTrue);
      expect(
        filter.apply(point(51.213, 5)).toJson().containsKey('hidden'),
        isFalse,
      );
    });

    test('10 onnauwkeurige punten na elkaar: kan niet meetellen', () {
      final TrackPointFilter filter = TrackPointFilter();

      for (int i = 0; i < 9; i++) {
        filter.apply(point(51.21, 40));
      }
      expect(filter.isTooInaccurate, isFalse);
      filter.apply(point(51.21, 40));
      expect(filter.isTooInaccurate, isTrue);
      filter.apply(point(51.21, 8));
      expect(filter.isTooInaccurate, isFalse);
    });
  });

  test('Street leest of ze vandaag goud is', () {
    final Street golden = Street.fromJson({
      'streetId': 'balen-wezel-middenstraat',
      'name': 'Middenstraat',
      'districtId': 'balen-wezel',
      'lengthMeters': 400,
      'lines': const [],
      'golden': true,
    });

    expect(golden.isGolden, isTrue);
  });
}
