// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/viewmodels/street_tiles_view_model.dart';

/// De straten rond een wandeling.
///
/// - Onder het spoor getekend, zodat je ziet door welke straten je loopt en
///   van wie ze zijn ([streets]).
/// - Tijdens het opnemen: in welke straat je nu loopt ([currentStreet]),
///   hoeveel van die straat je al gewandeld hebt ([currentCoveragePercent])
///   en ongeveer hoeveel punten je wandeling oplevert ([estimatedPoints]).
///
/// De echte punten rekent de server bij het bewaren, met alle regels. Dit is
/// een schatting: 1 punt per 10 m, +25% vanaf 90% van een straat en de
/// weerbonus van nu. Of een straat nieuw is voor jou
/// (x2), weet de app niet; die bonus zie je pas in het resultaat.
///
/// Lukt het laden van een vak niet, dan blijft enkel het spoor staan: de
/// straten zijn hier achtergrond. Het vak wordt bij het volgende punt opnieuw
/// geprobeerd. Elk vak verschijnt zodra het binnen is; vakken die de
/// spelkaart al had, staan er meteen ([StreetTilesViewModel]).
class WalkStreetsViewModel extends ChangeNotifier {
  WalkStreetsViewModel({
    required MapService mapService,
    DateTime Function()? now,
  }) : _tiles = StreetTilesViewModel(mapService: mapService, now: now) {
    _tiles.addListener(_notify);
  }

  /// Een punt telt voor de dichtste straat binnen deze afstand, zoals op de
  /// server.
  static const double matchMeters = 20;

  /// Langere stukken tussen twee punten tellen niet (GPS-sprong of pauze).
  static const double maxStepMeters = 100;

  static const Distance _distance = Distance();

  final StreetTilesViewModel _tiles;
  final Map<String, double> _walkedMeters = {};
  List<LatLng> _track = const [];
  LatLng? _previous;
  bool _isDisposed = false;

  /// De straat waarin je nu loopt, of null.
  Street? currentStreet;

  /// Alle geladen straten.
  List<Street> get streets => _tiles.streets;

  /// `true` zolang er vakken opgehaald worden.
  bool get isLoading => _tiles.isLoading;

  /// `true` als een vak niet opgehaald kon worden.
  bool get hasError => _tiles.hasError;

  /// Deel van [currentStreet] dat je deze wandeling al gewandeld hebt (0–100).
  int get currentCoveragePercent {
    final Street? street = currentStreet;
    if (street == null || street.lengthMeters <= 0) return 0;
    final double walked = _walkedMeters[street.streetId] ?? 0;
    return math.min(100, (walked / street.lengthMeters * 100).round());
  }

  /// Geschatte punten van de wandeling tot nu, met [weatherMultiplier] als
  /// weerbonus (1 zonder bonus).
  int estimatedPoints([double weatherMultiplier = 1]) {
    double total = 0;
    _walkedMeters.forEach((streetId, meters) {
      final Street? street = _tiles.streetsById[streetId];
      double points = (meters / 10).floorToDouble();
      if (street != null &&
          street.lengthMeters > 0 &&
          meters >= 0.9 * street.lengthMeters) {
        points *= 1.25;
      }
      total += points;
    });
    return (total * weatherMultiplier).floor();
  }

  /// Een nieuw punt van de opname. [newSegment] = het eerste punt na een
  /// pauze: het stuk ervoor telt niet.
  void addPoint(LatLng point, {bool newSegment = false}) {
    loadAround(point);
    final LatLng? previous = newSegment ? null : _previous;
    _previous = point;
    if (previous == null) return;
    final double step = _distance.as(LengthUnit.Meter, previous, point);
    if (step <= 0 || step > maxStepMeters) return;
    final LatLng middle = LatLng(
      (previous.latitude + point.latitude) / 2,
      (previous.longitude + point.longitude) / 2,
    );
    final Street? street = nearestStreet(middle);
    currentStreet = street;
    if (street != null) {
      _walkedMeters.update(
        street.streetId,
        (meters) => meters + step,
        ifAbsent: () => step,
      );
    }
    _notify();
  }

  /// Laadt het vak rond [position] en de 8 vakken eromheen.
  Future<void> loadAround(LatLng position) {
    final MapTile center = MapTile.containing(position);
    return _load([...center.ring(0), ...center.ring(1)]);
  }

  /// Laadt alle vakken waar [track] door loopt (bewaarde wandeling), ook
  /// tussen twee punten: een ingekort spoor heeft op een rechte weg soms
  /// meer dan een vak tussen twee punten.
  Future<void> loadForTrack(List<LatLng> track) {
    _track = track;
    return _load(MapTile.alongTrack(track));
  }

  /// Probeert de vakken van de bewaarde wandeling opnieuw.
  Future<void> retry() {
    _tiles.retryNow();
    return loadForTrack(_track);
  }

  /// De dichtste straat binnen [matchMeters] van [point], of null.
  Street? nearestStreet(LatLng point) {
    Street? best;
    double bestMeters = matchMeters;
    for (final Street street in _tiles.streetsById.values) {
      for (final List<LatLng> line in street.lines) {
        for (int i = 0; i + 1 < line.length; i++) {
          final double meters = _metersToSegment(point, line[i], line[i + 1]);
          if (meters <= bestMeters) {
            bestMeters = meters;
            best = street;
          }
        }
      }
    }
    return best;
  }

  Future<void> _load(Iterable<MapTile> tiles) => _tiles.load(tiles);

  /// Afstand in meter van [p] tot het stuk [a]–[b], in een vlakke benadering
  /// rond [p] (goed genoeg binnen enkele honderden meter).
  static double _metersToSegment(LatLng p, LatLng a, LatLng b) {
    final double cosLat = math.cos(p.latitude * math.pi / 180);
    const double metersPerDegree = 111320;
    double x(LatLng q) =>
        (q.longitude - p.longitude) * cosLat * metersPerDegree;
    double y(LatLng q) => (q.latitude - p.latitude) * metersPerDegree;
    final double ax = x(a), ay = y(a), bx = x(b), by = y(b);
    final double dx = bx - ax, dy = by - ay;
    final double lengthSquared = dx * dx + dy * dy;
    double t = lengthSquared == 0 ? 0 : -(ax * dx + ay * dy) / lengthSquared;
    t = t.clamp(0, 1);
    final double cx = ax + t * dx, cy = ay + t * dy;
    return math.sqrt(cx * cx + cy * cy);
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _tiles.dispose();
    super.dispose();
  }
}
