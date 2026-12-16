import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/map_tile.dart';

void main() {
  group('MapTile', () {
    test('containing kiest het vak waarin het punt ligt', () {
      final MapTile tile = MapTile.containing(const LatLng(51.172, 5.17));

      expect(tile, const MapTile(323, 5117));
    });

    test('bounds is de rechthoek van het vak en bevat het punt', () {
      final MapTile tile = MapTile.containing(const LatLng(51.172, 5.17));

      expect(tile.bounds.minLon, closeTo(5.168, 1e-9));
      expect(tile.bounds.maxLon, closeTo(5.184, 1e-9));
      expect(tile.bounds.minLat, closeTo(51.17, 1e-9));
      expect(tile.bounds.maxLat, closeTo(51.18, 1e-9));
    });

    test('ring 0 is het vak zelf', () {
      expect(const MapTile(3, 4).ring(0), [const MapTile(3, 4)]);
    });

    test('ring 1 heeft 8 vakken en ring 2 heeft er 16, zonder dubbels', () {
      const MapTile center = MapTile(3, 4);

      expect(center.ring(1).toSet(), hasLength(8));
      expect(center.ring(2).toSet(), hasLength(16));
      expect(center.ring(1), isNot(contains(center)));
      expect(center.ring(2), contains(const MapTile(5, 6)));
    });

    test('twee vakken met dezelfde kolom en rij zijn gelijk', () {
      expect(const MapTile(1, 2), const MapTile(1, 2));
      expect(const MapTile(1, 2).hashCode, const MapTile(1, 2).hashCode);
      expect(const MapTile(1, 2), isNot(const MapTile(2, 1)));
    });

    test('alongTrack geeft ook de vakken tussen twee verre punten', () {
      // Een rechte weg van 4 vakken lang met enkel een begin- en eindpunt
      // (zoals een ingekort spoor).
      final Set<MapTile> tiles = MapTile.alongTrack(const [
        LatLng(51.175, 5.170),
        LatLng(51.175, 5.234),
      ]);

      expect(tiles, {
        const MapTile(323, 5117),
        const MapTile(324, 5117),
        const MapTile(325, 5117),
        const MapTile(326, 5117),
        const MapTile(327, 5117),
      });
    });

    test('alongTrack met één punt of een leeg spoor', () {
      expect(MapTile.alongTrack(const [LatLng(51.172, 5.17)]), {
        const MapTile(323, 5117),
      });
      expect(MapTile.alongTrack(const []), isEmpty);
    });
  });
}
