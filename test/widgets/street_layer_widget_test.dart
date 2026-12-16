import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/street_layer_widget.dart';

void main() {
  const Street owned = Street(
    streetId: 'balen-olmen-molenweg',
    name: 'Molenweg',
    districtId: 'balen-olmen',
    lengthMeters: 120,
    lines: [
      [LatLng(51.172, 5.172), LatLng(51.172, 5.174)],
    ],
    ownerName: 'StapGraaf42',
    ownerColor: '#C4552D',
    isGolden: true,
  );

  Future<List<Polyline<Street>>> polylines(
    WidgetTester tester, {
    required bool showOwners,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: FlutterMap(
          options: const MapOptions(
            initialCenter: LatLng(51.172, 5.173),
            initialZoom: 16,
          ),
          children: [
            StreetLayerWidget(streets: const [owned], showOwners: showOwners),
          ],
        ),
      ),
    );
    return tester
        .widget<PolylineLayer<Street>>(find.byType(PolylineLayer<Street>))
        .polylines;
  }

  testWidgets('spelkaart: een veroverde straat in de kleur van de eigenaar', (
    tester,
  ) async {
    final Polyline<Street> line = (await polylines(
      tester,
      showOwners: true,
    )).single;

    expect(line.color, AppColors.fromHex('#C4552D'));
  });

  testWidgets('zonder eigenaars: dezelfde straat grijs, zonder gouden rand', (
    tester,
  ) async {
    final Polyline<Street> line = (await polylines(
      tester,
      showOwners: false,
    )).single;
    final ColorScheme colors = AppTheme.light().colorScheme;

    expect(line.color, colors.outline);
    expect(line.borderColor, colors.surface);
  });
}
