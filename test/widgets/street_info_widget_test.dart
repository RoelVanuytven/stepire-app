import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/street.dart';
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
}
