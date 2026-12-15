import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/weather_bonus.dart';
import 'package:stepire_app/widgets/weather_bonus_chip_widget.dart';

void main() {
  group('WeatherBonus', () {
    test('leest de waarde van de API; onbekend is geen bonus', () {
      expect(WeatherBonus.fromApi('RAIN'), WeatherBonus.rain);
      expect(WeatherBonus.fromApi('FROST'), WeatherBonus.frost);
      expect(WeatherBonus.fromApi('HEAT'), WeatherBonus.none);
      expect(WeatherBonus.fromApi(null), WeatherBonus.none);
      expect(WeatherBonus.rain.multiplier, 1.5);
      expect(WeatherBonus.none.multiplier, 1);
    });

    test('een wandeling leest haar weerbonus', () {
      final Walk walk = Walk.fromJson({
        'walkId': 'w1',
        'name': 'Regenwandeling',
        'startedAt': '2026-12-15T07:00:00Z',
        'endedAt': '2026-12-15T07:30:00Z',
        'status': 'SCORED',
        'distanceMeters': 1000,
        'points': 150,
        'weatherBonus': 'RAIN',
      });

      expect(walk.weatherBonus, WeatherBonus.rain);
    });
  });

  group('WeatherBonusChipWidget', () {
    Widget app(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );

    testWidgets('toont regenbonus met de vermenigvuldiging', (tester) async {
      await tester.pumpWidget(
        app(const WeatherBonusChipWidget(bonus: WeatherBonus.rain)),
      );

      expect(find.text('Regenbonus x1,5'), findsOneWidget);
    });

    testWidgets('zonder bonus niets', (tester) async {
      await tester.pumpWidget(
        app(const WeatherBonusChipWidget(bonus: WeatherBonus.none)),
      );

      expect(find.byType(Chip), findsNothing);
    });
  });
}
