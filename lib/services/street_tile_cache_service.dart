import 'dart:collection';

import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street_tile.dart';

/// Onthoudt de laatst geladen vakken met straten, voor de hele app.
///
/// - De kaart, een wandeling openen en het opnemen gebruiken dezelfde
///   vakken: wat de kaart al heeft, staat er bij een wandeling meteen.
/// - Een vak is [isFresh] tot [freshFor] na het ophalen. Daarna toont de app
///   het bewaarde vak meteen en haalt ze het stil opnieuw op (de eigenaars en
///   hun kleuren kunnen veranderd zijn).
/// - Na een wandeling zet [markAllStale] alles op "opnieuw ophalen", maar de
///   straten blijven zichtbaar tot het nieuwe antwoord er is.
/// - Hoogstens [maxTiles] vakken: het langst niet gebruikte vak valt eerst weg.
class StreetTileCacheService {
  StreetTileCacheService({
    this.freshFor = const Duration(minutes: 2),
    this.maxTiles = 400,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// Hoe lang een vak niet opnieuw opgehaald wordt.
  final Duration freshFor;

  /// Hoeveel vakken er hoogstens in het geheugen staan (±25 kB per vak).
  final int maxTiles;

  final DateTime Function() _now;

  // Een LinkedHashMap onthoudt de volgorde: vooraan het langst niet gebruikt.
  final LinkedHashMap<MapTile, StreetTile> _tiles = LinkedHashMap();
  DateTime? _staleBefore;

  /// De klok waarmee vakken een tijdstip krijgen.
  DateTime now() => _now();

  /// Aantal bewaarde vakken.
  int get length => _tiles.length;

  /// Het bewaarde vak, of null.
  StreetTile? get(MapTile tile) {
    final StreetTile? found = _tiles.remove(tile);
    if (found != null) _tiles[tile] = found;
    return found;
  }

  /// Bewaart [tile] (vervangt een ouder antwoord).
  void put(StreetTile tile) {
    _tiles.remove(tile.tile);
    _tiles[tile.tile] = tile;
    while (_tiles.length > maxTiles) {
      _tiles.remove(_tiles.keys.first);
    }
  }

  /// `true` als [tile] recent genoeg is om niet opnieuw op te halen.
  bool isFresh(StreetTile tile) {
    final DateTime? staleBefore = _staleBefore;
    if (staleBefore != null && !tile.fetchedAt.isAfter(staleBefore)) {
      return false;
    }
    return _now().difference(tile.fetchedAt) < freshFor;
  }

  /// Alle vakken opnieuw ophalen bij het volgende gebruik (na een wandeling).
  void markAllStale() {
    _staleBefore = _now();
  }

  /// Vergeet alles (bv. bij afmelden).
  void clear() {
    _tiles.clear();
    _staleBefore = null;
  }
}
