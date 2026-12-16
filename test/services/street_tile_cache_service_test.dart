import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street_tile.dart';
import 'package:stepire_app/services/street_tile_cache_service.dart';

void main() {
  DateTime now = DateTime(2026, 12, 16, 10);

  StreetTile tileAt(int x, DateTime fetchedAt) => StreetTile(
    tile: MapTile(x, 0),
    streets: const [],
    json: const [],
    fetchedAt: fetchedAt,
  );

  StreetTileCacheService cache({int maxTiles = 400}) =>
      StreetTileCacheService(maxTiles: maxTiles, now: () => now);

  group('StreetTileCacheService', () {
    setUp(() => now = DateTime(2026, 12, 16, 10));

    test('bewaart een vak en geeft het terug', () {
      final StreetTileCacheService tiles = cache();
      tiles.put(tileAt(1, now));

      expect(tiles.get(const MapTile(1, 0)), isNotNull);
      expect(tiles.get(const MapTile(2, 0)), isNull);
    });

    test('een vak is vers tot 2 minuten na het ophalen', () {
      final StreetTileCacheService tiles = cache();
      final StreetTile tile = tileAt(1, now);
      tiles.put(tile);

      now = now.add(const Duration(minutes: 1));
      expect(tiles.isFresh(tile), isTrue);
      now = now.add(const Duration(minutes: 2));
      expect(tiles.isFresh(tile), isFalse);
    });

    test('na een wandeling is niets meer vers, maar alles blijft bewaard', () {
      final StreetTileCacheService tiles = cache();
      final StreetTile tile = tileAt(1, now);
      tiles.put(tile);

      tiles.markAllStale();

      expect(tiles.isFresh(tile), isFalse);
      expect(tiles.get(const MapTile(1, 0)), same(tile));
      // Een vak dat daarna opgehaald wordt, is wel weer vers.
      now = now.add(const Duration(seconds: 1));
      expect(tiles.isFresh(tileAt(1, now)), isTrue);
    });

    test('vol: het langst niet gebruikte vak valt weg', () {
      final StreetTileCacheService tiles = cache(maxTiles: 2);
      tiles.put(tileAt(1, now));
      tiles.put(tileAt(2, now));
      tiles.get(const MapTile(1, 0));
      tiles.put(tileAt(3, now));

      expect(tiles.length, 2);
      expect(tiles.get(const MapTile(2, 0)), isNull);
      expect(tiles.get(const MapTile(1, 0)), isNotNull);
    });
  });
}
