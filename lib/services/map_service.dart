import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/municipality.dart';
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
}
