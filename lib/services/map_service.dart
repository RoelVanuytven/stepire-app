import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_client.dart';

/// Alle aanroepen rond de kaart: de gemeenten van het speelgebied en de
/// straten in een gebied.
class MapService {
  MapService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// De gemeenten waarvan de straten ingeladen zijn, met hun deelgemeenten.
  Future<List<Municipality>> fetchMunicipalities() async {
    final List<dynamic> body = await _apiClient.getList('/map/municipalities');
    return body
        .map((item) => Municipality.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// De straten die het gebied [bounds] raken.
  Future<List<Street>> fetchStreets(GeoBounds bounds) async {
    final List<dynamic> body = await _apiClient.getList(
      '/map/streets?bbox=${bounds.toQuery()}',
    );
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
}
