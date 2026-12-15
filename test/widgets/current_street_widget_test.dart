import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/weather_bonus.dart';
import 'package:stepire_app/models/weather_now.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/widgets/current_street_widget.dart';
import 'package:stepire_app/widgets/record_controls_widget.dart';
import 'package:stepire_app/widgets/weather_now_chip_widget.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );

  const Street kerkstraat = Street(
    streetId: 'balen-wezel-middenstraat',
    name: 'Middenstraat',
    districtId: 'balen-wezel',
    lengthMeters: 400,
    lines: [],
  );

  testWidgets('CurrentStreetWidget toont de straat en het percentage', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const CurrentStreetWidget(street: kerkstraat, percent: 41)),
    );

    expect(find.text('Middenstraat'), findsOneWidget);
    expect(find.text('41%'), findsOneWidget);
  });

  testWidgets('CurrentStreetWidget vanaf 90% meldt de bonus', (tester) async {
    await tester.pumpWidget(
      wrap(const CurrentStreetWidget(street: kerkstraat, percent: 95)),
    );

    expect(find.text('95% · +25%'), findsOneWidget);
  });

  testWidgets('RecordControlsWidget: pauze, hervatten en stoppen', (
    tester,
  ) async {
    int paused = 0;
    int resumed = 0;
    Widget controls(RecordStatus status) => wrap(
      RecordControlsWidget(
        status: status,
        canRetrySave: false,
        onStart: () {},
        onStop: () {},
        onRetrySave: () {},
        onPause: () => paused++,
        onResume: () => resumed++,
      ),
    );

    await tester.pumpWidget(controls(RecordStatus.recording));
    await tester.tap(find.text('Pauze'));
    expect(find.text('Stoppen en bewaren'), findsOneWidget);

    await tester.pumpWidget(controls(RecordStatus.paused));
    await tester.tap(find.text('Hervatten'));

    expect(paused, 1);
    expect(resumed, 1);
  });

  testWidgets('WeatherNowChipWidget toont de bonus of de temperatuur', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const WeatherNowChipWidget(
          weather: WeatherNow(bonus: WeatherBonus.rain),
        ),
      ),
    );
    expect(find.text('Regen x1,5'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        const WeatherNowChipWidget(
          weather: WeatherNow(
            bonus: WeatherBonus.none,
            temperatureCelsius: 7.6,
          ),
        ),
      ),
    );
    expect(find.text('Geen weerbonus · 8 °C'), findsOneWidget);
  });
}
