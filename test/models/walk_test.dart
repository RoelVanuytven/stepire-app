import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/walk.dart';

import '../helpers/test_data.dart';

void main() {
  group('Walk', () {
    test('fromJson leest punten, straten en spoor', () {
      final Walk walk = Walk.fromJson(
        jsonDecode(testWalkJson) as Map<String, dynamic>,
      );

      expect(walk.walkId, 'w1');
      expect(walk.name, 'Avondwandeling');
      expect(walk.note, 'Mooi weer');
      expect(walk.isPending, isFalse);
      expect(walk.points, 184);
      expect(walk.distanceMeters, 2300);
      expect(walk.duration, const Duration(minutes: 42));
      expect(walk.streets, hasLength(2));
      expect(walk.conqueredCount, 1);
      expect(walk.track.first, const LatLng(51.170, 5.170));
    });

    test('een wandeling in berekening heeft geen spoor en geen straten', () {
      final Walk walk = Walk.fromJson(
        jsonDecode(testPendingWalkJson) as Map<String, dynamic>,
      );

      expect(walk.isPending, isTrue);
      expect(walk.note, isNull);
      expect(walk.streets, isEmpty);
      expect(walk.track, isEmpty);
    });
  });

  group('GpsPoint', () {
    test('toJson stuurt de tijd in UTC', () {
      final GpsPoint point = GpsPoint(
        lat: 51.17,
        lon: 5.17,
        time: DateTime.utc(2026, 12, 14, 17),
        accuracyMeters: 6.5,
      );

      expect(point.toJson(), {
        'lat': 51.17,
        'lon': 5.17,
        'time': '2026-12-14T17:00:00.000Z',
        'accuracyMeters': 6.5,
      });
    });
  });
}
