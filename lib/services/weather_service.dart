import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/weather_now.dart';
import 'package:stepire_app/services/api_client.dart';

/// Het weer van nu, via de gateway (`GET /weather/bonus`).
class WeatherService {
  WeatherService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// De weerbonus en temperatuur van nu op [position].
  Future<WeatherNow> now(LatLng position) async {
    final Map<String, dynamic> body = await _apiClient.getJson(
      '/weather/bonus?lat=${position.latitude.toStringAsFixed(5)}'
      '&lon=${position.longitude.toStringAsFixed(5)}',
    );
    return WeatherNow.fromJson(body);
  }
}
