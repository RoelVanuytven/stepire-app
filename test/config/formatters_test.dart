import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/formatters.dart';

void main() {
  group('Formatters', () {
    test('afstand in meter of kilometer met een komma', () {
      expect(Formatters.distance(850.4), '850 m');
      expect(Formatters.distance(2300), '2,3 km');
      expect(Formatters.distance(12450), '12,4 km');
    });

    test('klok tijdens het opnemen', () {
      expect(Formatters.clock(const Duration(seconds: 42)), '0:42');
      expect(Formatters.clock(const Duration(minutes: 7, seconds: 5)), '7:05');
      expect(
        Formatters.clock(const Duration(hours: 1, minutes: 5, seconds: 9)),
        '1:05:09',
      );
    });

    test('duur van een wandeling', () {
      expect(Formatters.duration(const Duration(minutes: 42)), '42 min');
      expect(
        Formatters.duration(const Duration(hours: 1, minutes: 5)),
        '1 u 05',
      );
    });

    test('datum en uur', () {
      expect(
        Formatters.dateTime(DateTime(2026, 12, 14, 17, 5)),
        '14 dec. 17:05',
      );
      expect(Formatters.dateTime(DateTime(2027, 1, 3, 9, 0)), '3 jan. 09:00');
    });
  });
}
