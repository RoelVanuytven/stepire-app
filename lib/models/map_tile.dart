import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/geo_bounds.dart';

/// Eén vak van het rooster waarin de app de kaart opvraagt.
///
/// De kaart is verdeeld in vaste vakken van ongeveer 1,1 km op 1,1 km. De
/// app vraagt de straten per vak op en onthoudt welke vakken al geladen
/// zijn. Zo blijft elk antwoord klein en wordt niets twee keer opgehaald.
class MapTile {
  const MapTile(this.x, this.y);

  /// Het vak waarin [position] ligt.
  factory MapTile.containing(LatLng position) {
    return MapTile(
      (position.longitude / lonSize).floor(),
      (position.latitude / latSize).floor(),
    );
  }

  /// Alle vakken waar het spoor [track] door loopt, ook tussen twee punten
  /// (om de ±250 m een tussenpunt).
  static Set<MapTile> alongTrack(List<LatLng> track) {
    final Set<MapTile> tiles = {};
    for (int i = 0; i < track.length; i++) {
      tiles.add(MapTile.containing(track[i]));
      if (i == 0) continue;
      final LatLng from = track[i - 1];
      final LatLng to = track[i];
      final double lonSteps = (to.longitude - from.longitude).abs() / lonSize;
      final double latSteps = (to.latitude - from.latitude).abs() / latSize;
      final int steps = ((lonSteps > latSteps ? lonSteps : latSteps) * 4)
          .ceil();
      for (int step = 1; step < steps; step++) {
        final double t = step / steps;
        tiles.add(
          MapTile.containing(
            LatLng(
              from.latitude + (to.latitude - from.latitude) * t,
              from.longitude + (to.longitude - from.longitude) * t,
            ),
          ),
        );
      }
    }
    return tiles;
  }

  /// Breedte van een vak in graden lengte (ongeveer 1,1 km bij ons).
  static const double lonSize = 0.016;

  /// Hoogte van een vak in graden breedte (ongeveer 1,1 km).
  static const double latSize = 0.010;

  /// Kolom in het rooster (west naar oost).
  final int x;

  /// Rij in het rooster (zuid naar noord).
  final int y;

  /// De rechthoek van dit vak.
  GeoBounds get bounds {
    return GeoBounds(
      minLon: x * lonSize,
      minLat: y * latSize,
      maxLon: (x + 1) * lonSize,
      maxLat: (y + 1) * latSize,
    );
  }

  /// De vakken op precies [distance] vakken afstand: ring 0 is het vak zelf,
  /// ring 1 de 8 vakken errond, ring 2 de 16 daarrond.
  List<MapTile> ring(int distance) {
    if (distance == 0) {
      return [this];
    }
    final List<MapTile> tiles = [];
    for (int dx = -distance; dx <= distance; dx++) {
      for (int dy = -distance; dy <= distance; dy++) {
        final bool onEdge = dx.abs() == distance || dy.abs() == distance;
        if (onEdge) {
          tiles.add(MapTile(x + dx, y + dy));
        }
      }
    }
    return tiles;
  }

  @override
  bool operator ==(Object other) {
    return other is MapTile && other.x == x && other.y == y;
  }

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'MapTile($x, $y)';
}
