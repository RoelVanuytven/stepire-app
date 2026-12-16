import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/widgets/route_endpoint_widget.dart';
import 'package:stepire_app/widgets/street_layer_widget.dart';
import 'package:stepire_app/widgets/track_map_widget.dart';
import 'package:stepire_app/widgets/walk_details_widget.dart';

import '../helpers/test_data.dart';

void main() {
  final Walk walk = Walk.fromJson(
    json.decode(testWalkJson) as Map<String, dynamic>,
  );

  Widget app(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );

  testWidgets('terwijl de straten laden staat er een melding op de kaart', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(WalkDetailsWidget(walk: walk, isLoadingStreets: true)),
    );

    expect(find.text('Straten laden…'), findsOneWidget);
  });

  testWidgets('mislukt: melding met knop om opnieuw te proberen', (
    tester,
  ) async {
    int retries = 0;
    await tester.pumpWidget(
      app(
        WalkDetailsWidget(
          walk: walk,
          hasStreetsError: true,
          onRetryStreets: () => retries++,
        ),
      ),
    );

    expect(find.text('Niet alle straten geladen'), findsOneWidget);
    await tester.tap(find.text('Opnieuw'));
    expect(retries, 1);
  });

  testWidgets('geladen: geen melding', (tester) async {
    await tester.pumpWidget(app(WalkDetailsWidget(walk: walk)));

    expect(find.text('Straten laden…'), findsNothing);
  });

  testWidgets('je route centraal: begin, einde en grijze straten', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(WalkDetailsWidget(walk: walk, routeColorHex: '#3E7C74')),
    );

    final TrackMapWidget map = tester.widget(find.byType(TrackMapWidget));
    expect(map.showOwners, isFalse);
    expect(map.routeColor, const Color(0xFF3E7C74));
    expect(find.byType(RouteEndpointWidget), findsNWidgets(2));
    expect(
      tester
          .widgetList<RouteEndpointWidget>(find.byType(RouteEndpointWidget))
          .map((marker) => marker.isFinish),
      unorderedEquals([false, true]),
    );
    expect(find.byType(StreetLayerWidget), findsNothing);
  });
}
