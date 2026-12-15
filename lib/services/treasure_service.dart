import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/treasure.dart';
import 'package:stepire_app/services/api_client.dart';

/// Je schatkist van vandaag via de gateway (`GET /treasure`).
class TreasureService {
  TreasureService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// De kist van vandaag rond [position], of null als er in de buurt geen
  /// nieuwe straat ligt (204, of een antwoord zonder kist).
  Future<Treasure?> today(LatLng position) async {
    final Map<String, dynamic> body = await _apiClient.getJson(
      '/treasure?lat=${position.latitude.toStringAsFixed(5)}'
      '&lon=${position.longitude.toStringAsFixed(5)}',
    );
    if (body['streetId'] is! String || body['position'] is! List) return null;
    return Treasure.fromJson(body);
  }
}
