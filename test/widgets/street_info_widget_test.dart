import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/street_birthday.dart';
import 'package:stepire_app/widgets/street_info_widget.dart';

void main() {
  const Street street = Street(
    streetId: 'balen-olmen-kerkstraat',
    name: 'Kerkstraat',
    districtId: 'balen-olmen',
    lengthMeters: 340,
    lines: [
      [LatLng(51.17, 5.17), LatLng(51.171, 5.171)],
    ],
  );

  Widget app(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );

  testWidgets('met een actie toont het paneel de knop naar de ranking', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      app(
        StreetInfoWidget(
          street: street,
          districtName: 'Olmen',
          onShowRanking: () => taps++,
        ),
      ),
    );

    await tester.tap(find.text('Ranking van deze straat'));

    expect(taps, 1);
  });

  testWidgets('zonder actie geen knop', (tester) async {
    await tester.pumpWidget(
      app(const StreetInfoWidget(street: street, districtName: 'Olmen')),
    );

    expect(find.text('Ranking van deze straat'), findsNothing);
    expect(find.text('Vrij'), findsOneWidget);
  });

  testWidgets('jarige straat: chip en knop naar het straatverhaal', (
    tester,
  ) async {
    int stories = 0;
    await tester.pumpWidget(
      app(
        StreetInfoWidget(
          street: Street(
            streetId: street.streetId,
            name: street.name,
            districtId: street.districtId,
            lengthMeters: street.lengthMeters,
            lines: street.lines,
            birthday: const StreetBirthday(
              title: 'Sint-Jan',
              kind: 'FEESTDAG',
              multiplier: 3,
            ),
          ),
          districtName: 'Olmen',
          onShowStory: () => stories++,
        ),
      ),
    );

    expect(find.text('Jarig vandaag: x3'), findsOneWidget);
    expect(find.text('Vandaag feestdag van Sint-Jan'), findsOneWidget);
    await tester.tap(find.text('Straatverhaal'));
    expect(stories, 1);
  });
}
