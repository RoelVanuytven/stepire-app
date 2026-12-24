// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/street_tile.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';

/// Laadt straten per vak, voor de spelkaart, een wandeling en het opnemen.
///
/// - Staat een vak al in het geheugen van de app of op de gsm, dan
///   verschijnt het meteen; is het ouder dan een paar minuten, dan wordt het
///   daarna stil opnieuw opgehaald.
/// - Elk vak verschijnt zodra het binnen is: de luisteraars horen het per
///   vak, niet pas als alle vakken er zijn.
/// - Een vak dat mislukt of nog niet volledig is (de server laadt de gemeente
///   nog in), telt niet als geladen en wordt bij [load] opnieuw gevraagd.
class StreetTilesViewModel extends ChangeNotifier {
  StreetTilesViewModel({
    required MapService mapService,
    DateTime Function()? now,
  }) : _mapService = mapService,
       _now = now ?? DateTime.now;

  /// Een vak dat niet lukte (geen netwerk) of nog onvolledig is, vragen we
  /// pas na zoveel tijd opnieuw. Tijdens een opname komt er om de paar
  /// seconden een GPS-punt binnen: zonder deze rem zou de app zonder netwerk
  /// bij elk punt opnieuw alle vakken proberen (batterij en data).
  static const Duration retryWait = Duration(seconds: 30);

  final DateTime Function() _now;
  final Map<MapTile, DateTime> _waitUntil = {};

  final MapService _mapService;
  final Map<String, Street> _streets = {};
  final Set<MapTile> _loaded = {};
  final Set<MapTile> _loading = {};
  final Set<MapTile> _incomplete = {};
  bool _isDisposed = false;

  /// `true` als een vak niet opgehaald kon worden en er ook niets van in het
  /// geheugen stond.
  bool hasError = false;

  /// De melding van de laatste fout.
  String? errorMessage;

  /// Alle geladen straten, per sleutel.
  Map<String, Street> get streetsById => _streets;

  /// Alle geladen straten.
  List<Street> get streets => _streets.values.toList(growable: false);

  /// `true` zolang er vakken opgehaald worden.
  bool get isLoading => _loading.isNotEmpty;

  /// `true` als er vakken zijn waar de server nog een gemeente inlaadt.
  bool get hasIncompleteTiles => _incomplete.isNotEmpty;

  /// `true` als [tile] geladen (en volledig) is.
  bool isLoaded(MapTile tile) => _loaded.contains(tile);

  /// Laadt de vakken van [tiles] die nog niet geladen zijn of bezig zijn,
  /// allemaal tegelijk. Klaar als ze allemaal binnen (of mislukt) zijn.
  Future<void> load(Iterable<MapTile> tiles) async {
    final List<MapTile> missing = tiles
        .where(
          (tile) =>
              !_loaded.contains(tile) &&
              !_loading.contains(tile) &&
              !_mustWait(tile),
        )
        .toSet()
        .toList();
    if (missing.isEmpty) return;
    _loading.addAll(missing);
    _notify();
    await Future.wait(missing.map(_loadTile));
  }

  /// Vergeet alle geladen vakken: bij het volgende [load] wordt alles opnieuw
  /// gevraagd (bewaarde vakken verschijnen wel meteen). De straten blijven
  /// zichtbaar tot de nieuwe antwoorden er zijn.
  void forgetLoaded() {
    _loaded.clear();
    _incomplete.clear();
    _waitUntil.clear();
  }

  /// De speler vraagt zelf opnieuw te proberen: niet wachten.
  void retryNow() {
    hasError = false;
    _waitUntil.clear();
  }

  bool _mustWait(MapTile tile) {
    final DateTime? until = _waitUntil[tile];
    return until != null && _now().isBefore(until);
  }

  Future<void> _loadTile(MapTile tile) async {
    StreetTile? cached;
    try {
      // Eerst het geheugen (meteen), anders wat op de gsm bewaard is.
      cached =
          _mapService.cachedTile(tile) ?? await _mapService.storedTile(tile);
      if (cached != null) {
        _apply(cached.streets);
        if (_mapService.isFresh(cached)) {
          _markLoaded(tile, complete: true);
          return;
        }
        _notify();
      }
      final ({StreetTile tile, bool complete}) fresh = await _mapService
          .fetchTile(tile);
      _apply(fresh.tile.streets);
      _markLoaded(tile, complete: fresh.complete);
    } on ApiException catch (error) {
      // Met een bewaard vak blijft de kaart bruikbaar: geen foutmelding,
      // maar het vak wordt later wel opnieuw gevraagd.
      if (cached == null) {
        hasError = true;
        errorMessage = error.message;
      }
      _waitUntil[tile] = _now().add(retryWait);
    } finally {
      _loading.remove(tile);
      _notify();
    }
  }

  void _apply(List<Street> streets) {
    for (final Street street in streets) {
      _streets[street.streetId] = street;
    }
  }

  void _markLoaded(MapTile tile, {required bool complete}) {
    if (complete) {
      _loaded.add(tile);
      _incomplete.remove(tile);
      _waitUntil.remove(tile);
    } else {
      _incomplete.add(tile);
      _waitUntil[tile] = _now().add(retryWait);
    }
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
