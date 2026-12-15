// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/offline_map_store.dart';

/// Alle aanroepen rond de kaart: de gemeenten van het speelgebied en de
/// straten in een gebied.
class MapService {
  MapService({ApiClient? apiClient, OfflineMapStore? offline})
    : _apiClient = apiClient ?? ApiClient(),
      _offline = offline;

  final ApiClient _apiClient;
  final OfflineMapStore? _offline;

  /// De gemeenten waarvan de straten ingeladen zijn, met hun deelgemeenten.
  Future<List<Municipality>> fetchMunicipalities() async {
    final OfflineMapStore? offline = _offline;
    List<dynamic> body;
    try {
      body = await _apiClient.getList('/map/municipalities');
      if (offline != null) await offline.saveMunicipalities(body);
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
    final ({List<dynamic> body, Map<String, String> headers}) answer;
    try {
      answer = await _apiClient.getListWithHeaders(
        '/map/streets?bbox=${bounds.toQuery()}',
      );
    } on ApiException catch (error) {
      final OfflineMapStore? offline = _offline;
      if (!error.isNetworkError || offline == null) rethrow;
      if ((await offline.downloaded()).isEmpty) rethrow;
      return (streets: await offline.streetsIn(bounds), complete: true);
    }
    return (
      streets: answer.body
          .map((item) => Street.fromJson(item as Map<String, dynamic>))
          .toList(),
      complete: answer.headers['x-map-complete'] != 'false',
    );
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
