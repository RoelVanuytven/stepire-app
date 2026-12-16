// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:collection';

import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street_tile.dart';
import 'package:stepire_app/services/local_file_store.dart';

/// Onthoudt de geladen vakken met straten, voor de hele app, in het geheugen
/// en (met [files]) ook op de gsm.
///
/// - De kaart, een wandeling openen en het opnemen gebruiken dezelfde
///   vakken: wat de kaart al heeft, staat er bij een wandeling meteen.
/// - Op de gsm bewaard: na het herstarten van de app staan de straten er
///   meteen, ook met traag internet. Een bewaard vak blijft [keepFor] staan;
///   zijn er meer dan [maxStored], dan vallen de oudste eerst weg.
/// - Een vak is [isFresh] tot [freshFor] na het ophalen. Daarna toont de app
///   het bewaarde vak meteen en haalt ze het stil opnieuw op (de eigenaars en
///   hun kleuren kunnen veranderd zijn).
/// - Na een wandeling zet [markAllStale] alles op "opnieuw ophalen", maar de
///   straten blijven zichtbaar tot het nieuwe antwoord er is.
/// - Hoogstens [maxTiles] vakken in het geheugen: het langst niet gebruikte
///   vak valt eerst weg (het blijft wel op de gsm).
class StreetTileCacheService {
  StreetTileCacheService({
    LocalFileStore? files,
    this.freshFor = const Duration(minutes: 2),
    this.maxTiles = 400,
    this.keepFor = const Duration(days: 30),
    this.maxStored = 800,
    DateTime Function()? now,
  }) : _files = files,
       _now = now ?? DateTime.now;

  /// Begin van de bestandsnaam van een bewaard vak.
  static const String filePrefix = 'tile_';

  /// Hoe lang een vak niet opnieuw opgehaald wordt.
  final Duration freshFor;

  /// Hoeveel vakken er hoogstens in het geheugen staan (±25 kB per vak).
  final int maxTiles;

  /// Hoe lang een vak op de gsm bewaard blijft.
  final Duration keepFor;

  /// Hoeveel vakken er hoogstens op de gsm staan (±25 kB per vak).
  final int maxStored;

  final LocalFileStore? _files;
  final DateTime Function() _now;

  // Een LinkedHashMap onthoudt de volgorde: vooraan het langst niet gebruikt.
  final LinkedHashMap<MapTile, StreetTile> _tiles = LinkedHashMap();
  final Map<String, Future<void>> _writing = {};
  DateTime? _staleBefore;
  Future<void>? _cleanUp;

  /// De klok waarmee vakken een tijdstip krijgen.
  DateTime now() => _now();

  /// Aantal vakken in het geheugen.
  int get length => _tiles.length;

  /// Het vak uit het geheugen, of null.
  StreetTile? get(MapTile tile) {
    final StreetTile? found = _tiles.remove(tile);
    if (found != null) _tiles[tile] = found;
    return found;
  }

  /// Het vak uit het geheugen of anders van de gsm, of null.
  Future<StreetTile?> load(MapTile tile) async {
    final StreetTile? inMemory = get(tile);
    if (inMemory != null) return inMemory;
    final LocalFileStore? files = _files;
    if (files == null) return null;
    unawaited(removeOldTiles());
    try {
      final StreetTile? stored = StreetTile.fromStored(
        tile,
        await files.readJson(_fileName(tile)),
      );
      if (stored == null || _now().difference(stored.fetchedAt) > keepFor) {
        return null;
      }
      _remember(stored);
      return stored;
    } on Exception {
      return null;
    } on TypeError {
      // Een bestand van een oudere versie van de app: niet gebruiken.
      return null;
    }
  }

  /// Bewaart [tile] (vervangt een ouder antwoord), ook op de gsm.
  void put(StreetTile tile) {
    _remember(tile);
    final LocalFileStore? files = _files;
    if (files != null && tile.json.isNotEmpty) {
      unawaited(_write(files, tile));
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

  /// Ruimt één keer per start de bewaarde vakken op: ouder dan [keepFor]
  /// weg, en de oudste als er meer dan [maxStored] zijn. Gebeurt vanzelf bij
  /// het eerste [load]; de kaart wacht er niet op.
  Future<void> removeOldTiles() {
    final LocalFileStore? files = _files;
    if (files == null) return Future<void>.value();
    return _cleanUp ??= _removeOld(files);
  }

  /// Wacht tot alles op de gsm geschreven is (voor tests).
  Future<void> flush() => Future.wait(_writing.values.toList());

  void _remember(StreetTile tile) {
    _tiles.remove(tile.tile);
    _tiles[tile.tile] = tile;
    while (_tiles.length > maxTiles) {
      _tiles.remove(_tiles.keys.first);
    }
  }

  /// Schrijft één vak; schrijft de app hetzelfde vak twee keer kort na
  /// elkaar, dan wacht het tweede op het eerste.
  Future<void> _write(LocalFileStore files, StreetTile tile) {
    final String name = _fileName(tile.tile);
    final Future<void> previous = _writing[name] ?? Future<void>.value();
    final Future<void> next = previous.then((_) async {
      try {
        await files.writeJson(name, tile.toStored());
      } on Exception {
        // Vol of niet schrijfbaar: dan enkel in het geheugen.
      }
    });
    _writing[name] = next;
    return next.whenComplete(() {
      if (identical(_writing[name], next)) _writing.remove(name);
    });
  }

  Future<void> _removeOld(LocalFileStore files) async {
    try {
      final List<({String name, DateTime modified})> stored =
          await files.list(filePrefix)
            ..sort((a, b) => b.modified.compareTo(a.modified));
      final DateTime oldest = _now().subtract(keepFor);
      for (int i = 0; i < stored.length; i++) {
        if (i >= maxStored || stored[i].modified.isBefore(oldest)) {
          await files.delete(stored[i].name);
        }
      }
    } on Exception {
      // Opruimen is geen must: volgende start opnieuw.
    }
  }

  static String _fileName(MapTile tile) =>
      '$filePrefix${tile.x}_${tile.y}.json';
}
