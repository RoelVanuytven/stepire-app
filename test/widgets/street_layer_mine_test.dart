import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/street_layer_widget.dart';

Street _street(String id, String? owner) => Street(
  streetId: id,
  name: id,
  districtId: 'd',
  lengthMeters: 100,
  lines: const [
    [LatLng(51.0, 5.0), LatLng(51.001, 5.0)],
  ],
  ownerName: owner,
  ownerColor: owner == null ? null : '#3E7C74',
);

void main() {
  testWidgets('eigen straten zijn het dikst, met een donkere rand, bovenaan', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMap(
          options: const MapOptions(initialCenter: LatLng(51.0, 5.0)),
          children: [
            StreetLayerWidget(
              streets: [_street('mijn', 'Roel'), _street('ander', 'Fien')],
              myName: 'Roel',
            ),
          ],
        ),
      ),
    );

    final PolylineLayer<Street> layer = tester.widget(
      find.byType(PolylineLayer<Street>),
    );
    final Polyline<Street> last = layer.polylines.last;
    expect(last.hitValue!.streetId, 'mijn');
    expect(last.strokeWidth, MapConfig.myStreetWidth);
    expect(layer.polylines.first.strokeWidth, MapConfig.ownedStreetWidth);
  });
}
