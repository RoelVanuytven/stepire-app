// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/street_tile.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/services/street_tile_cache_service.dart';

/// Alle aanroepen rond de kaart: de gemeenten van het speelgebied en de
/// straten in een gebied.
///
/// Met [tiles] onthoudt de service de geladen vakken voor de hele app
/// ([cachedTile], [fetchTile]); zonder (in tests) wordt alles telkens
/// opgehaald.
class MapService {
  MapService({
    ApiClient? apiClient,
    OfflineMapStore? offline,
    StreetTileCacheService? tiles,
  }) : _apiClient = apiClient ?? ApiClient(),
       _offline = offline,
       _tiles = tiles;

  final ApiClient _apiClient;
  final OfflineMapStore? _offline;
  final StreetTileCacheService? _tiles;

  /// Het vak [tile] uit het geheugen van de app, of null.
  StreetTile? cachedTile(MapTile tile) => _tiles?.get(tile);

  /// Het vak [tile] uit het geheugen of van de gsm, of null.
  Future<StreetTile?> storedTile(MapTile tile) async => _tiles?.load(tile);

  /// De laatst gekende lijst gemeenten van de gsm (leeg als er geen is), om
  /// de kaart meteen te kunnen tonen.
  Future<List<Municipality>> storedMunicipalities() async {
    final OfflineMapStore? offline = _offline;
    if (offline == null) return const [];
    try {
      return (await offline.municipalities())
          .map((item) => Municipality.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError {
      return const [];
    }
  }

  /// `true` als [tile] zo recent is dat opnieuw ophalen niet nodig is.
  bool isFresh(StreetTile tile) => _tiles?.isFresh(tile) ?? false;

  /// Na een wandeling: alle bewaarde vakken bij het volgende gebruik
  /// opnieuw ophalen (de eigenaars kunnen veranderd zijn).
  void markTilesStale() => _tiles?.markAllStale();

  /// Haalt de straten van [tile] op en bewaart het vak als de kaart daar
  /// volledig is. `complete` zoals bij [fetchStreetsWithCoverage]. Zonder
  /// netwerk komen de straten uit de offline kaart (als die er is); die
  /// worden niet als vers vak bewaard.
  ///
  /// Kent de app het vak al, dan stuurt ze de ETag mee (sinds 0.18.0): is er
  /// niets veranderd, dan antwoordt de server 304 zonder inhoud en blijft het
  /// bewaarde vak, opnieuw bevestigd.
  Future<({StreetTile tile, bool complete})> fetchTile(MapTile tile) async {
    final StreetTile? known = _tiles?.get(tile);
    final ({List<dynamic>? body, Map<String, String> headers}) answer;
    try {
      answer = await _apiClient.getListIfChanged(
        '/map/streets?bbox=${tile.bounds.toQuery()}',
        etag: known?.etag,
      );
    } on ApiException catch (error) {
      final List<Street> offline = await _offlineStreets(error, tile.bounds);
      return (
        tile: StreetTile(
          tile: tile,
          streets: offline,
          json: const [],
          fetchedAt: _tiles?.now() ?? DateTime.now(),
        ),
        complete: true,
      );
    }
    final DateTime now = _tiles?.now() ?? DateTime.now();
    final bool complete = answer.headers['x-map-complete'] != 'false';
    final List<dynamic>? body = answer.body;
    final StreetTile result;
    if (body != null) {
      result = StreetTile.fromServer(
        tile,
        body,
        now,
        etag: answer.headers['etag'],
      );
    } else if (known != null) {
      result = known.confirmedAt(now);
    } else {
      throw const ApiException('De server gaf een onverwacht antwoord.');
    }
    // Een onvolledig vak niet bewaren: het moet opnieuw gevraagd worden.
    if (complete) _tiles?.put(result);
    return (tile: result, complete: complete);
  }

  /// De gemeenten waarvan de straten ingeladen zijn, met hun deelgemeenten.
  /// Met een bewaarde lijst vraagt de app enkel of er iets veranderd is
  /// (ETag, sinds 0.18.0); zo niet, dan blijft de bewaarde lijst.
  Future<List<Municipality>> fetchMunicipalities() async {
    final OfflineMapStore? offline = _offline;
    List<dynamic> body;
    try {
      final List<dynamic> stored = offline == null
          ? const []
          : await offline.municipalities();
      final ({List<dynamic>? body, Map<String, String> headers}) answer =
          await _apiClient.getListIfChanged(
            '/map/municipalities',
            etag: stored.isEmpty ? null : await offline!.municipalitiesEtag(),
          );
      body = answer.body ?? stored;
      if (offline != null && answer.body != null) {
        await offline.saveMunicipalities(body, etag: answer.headers['etag']);
      }
    } on ApiException catch (error) {
      if (!error.isNetworkError || offline == null) rethrow;
      body = await offline.municipalities();
      if (body.isEmpty) rethrow;
    }
    return body
        .map((item) => Municipality.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// De straten die het gebied [bounds] raken.
  Future<List<Street>> fetchStreets(GeoBounds bounds) async {
    return (await fetchStreetsWithCoverage(bounds)).streets;
  }

  /// De straten die het gebied [bounds] raken, en of de kaart daar volledig
  /// is. `complete` is `false` als de server in dat gebied nog een gemeente
  /// moet inladen (header `X-Map-Complete`, sinds 0.17.0). Zonder header of
  /// offline telt het gebied als volledig.
  Future<({List<Street> streets, bool complete})> fetchStreetsWithCoverage(
    GeoBounds bounds,
  ) async {
    final ({List<dynamic> body, bool complete}) answer;
    try {
      answer = await _fetchStreetsJson(bounds);
    } on ApiException catch (error) {
      return (streets: await _offlineStreets(error, bounds), complete: true);
    }
    return (
      streets: answer.body
          .map((item) => Street.fromJson(item as Map<String, dynamic>))
          .toList(),
      complete: answer.complete,
    );
  }

  Future<({List<dynamic> body, bool complete})> _fetchStreetsJson(
    GeoBounds bounds,
  ) async {
    final ({List<dynamic> body, Map<String, String> headers}) answer =
        await _apiClient.getListWithHeaders(
          '/map/streets?bbox=${bounds.toQuery()}',
        );
    return (
      body: answer.body,
      complete: answer.headers['x-map-complete'] != 'false',
    );
  }

  /// Zonder netwerk: de straten uit de offline kaart. Anders (of zonder
  /// offline kaart) gaat [error] door.
  Future<List<Street>> _offlineStreets(
    ApiException error,
    GeoBounds bounds,
  ) async {
    final OfflineMapStore? offline = _offline;
    if (!error.isNetworkError || offline == null) throw error;
    if ((await offline.downloaded()).isEmpty) throw error;
    return offline.streetsIn(bounds);
  }

  /// Hoogstens 3 lussen rond [start], de beste eerst: van ongeveer [km] km
  /// (ook met decimalen), of met [minPoints] de kortste lussen die minstens
  /// zoveel punten opleveren.
  Future<List<PlannedLoop>> fetchLoops(
    LatLng start, {
    double km = 4,
    int? minPoints,
  }) async {
    final String goal = minPoints != null
        ? 'minPoints=$minPoints'
        : 'km=${km == km.roundToDouble() ? km.round() : km.toStringAsFixed(1)}';
    final List<dynamic> body = await _apiClient.getList(
      '/map/loops?lat=${start.latitude.toStringAsFixed(5)}'
      '&lon=${start.longitude.toStringAsFixed(5)}&$goal',
    );
    return body
        .map((item) => PlannedLoop.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Bewaart alle straten van [municipality] op de gsm (offline gebruik).
  /// Geeft het aantal straten.
  Future<int> downloadMunicipality(Municipality municipality) async {
    final OfflineMapStore? offline = _offline;
    if (offline == null) {
      throw const ApiException('Offline bewaren kan niet op dit toestel.');
    }
    final List<dynamic> body = await _apiClient.getList(
      '/map/municipalities/${municipality.municipalityId}/streets',
    );
    await offline.saveMunicipality(
      municipalityId: municipality.municipalityId,
      name: municipality.name,
      streetsJson: body,
    );
    return body.length;
  }
}
