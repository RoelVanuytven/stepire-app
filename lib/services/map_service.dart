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
    final List<dynamic> body;
    try {
      body = await _apiClient.getList('/map/streets?bbox=${bounds.toQuery()}');
    } on ApiException catch (error) {
      final OfflineMapStore? offline = _offline;
      if (!error.isNetworkError || offline == null) rethrow;
      if ((await offline.downloaded()).isEmpty) rethrow;
      return offline.streetsIn(bounds);
    }
    return body
        .map((item) => Street.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Hoogstens 3 lussen van ongeveer [km] km rond [start], de beste eerst.
  Future<List<PlannedLoop>> fetchLoops(LatLng start, {int km = 4}) async {
    final List<dynamic> body = await _apiClient.getList(
      '/map/loops?lat=${start.latitude.toStringAsFixed(5)}'
      '&lon=${start.longitude.toStringAsFixed(5)}&km=$km',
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
