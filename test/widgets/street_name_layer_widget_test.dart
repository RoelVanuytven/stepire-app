import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/street_name_layer_widget.dart';

void main() {
  const Street street = Street(
    streetId: 'balen-olmen-kerkstraat',
    name: 'Kerkstraat',
    districtId: 'balen-olmen',
    lengthMeters: 340,
    lines: [
      [LatLng(51.172, 5.168), LatLng(51.172, 5.176)],
    ],
  );

  Future<void> show(WidgetTester tester, double zoom) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: FlutterMap(
          options: MapOptions(
            initialCenter: const LatLng(51.172, 5.172),
            initialZoom: zoom,
          ),
          children: const [
            StreetNameLayerWidget(streets: [street]),
          ],
        ),
      ),
    );
  }

  Finder namesPaint() => find.descendant(
    of: find.byType(StreetNameLayerWidget),
    matching: find.byType(CustomPaint),
  );

  testWidgets('ingezoomd: de straatnamen worden getekend', (tester) async {
    await show(tester, 17);

    expect(namesPaint(), findsOneWidget);
  });

  testWidgets('bij het openen van de spelkaart staan de namen er meteen', (
    tester,
  ) async {
    await show(tester, MapConfig.initialZoom);

    expect(namesPaint(), findsOneWidget);
  });

  testWidgets('uitgezoomd: geen straatnamen (anders een brij)', (tester) async {
    await show(tester, 14);

    expect(namesPaint(), findsNothing);
  });
}
