import 'package:stepire_app/models/badge.dart';
import 'package:stepire_app/models/radar_image.dart';
import 'package:stepire_app/services/api_client.dart';

/// Badges, het radarbeeld en de meldknop, via de gateway.
class GameService {
  GameService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Je badges, behaald of niet.
  Future<List<Badge>> fetchBadges() async {
    final List<dynamic> body = await _apiClient.getList('/badges');
    return body
        .map((item) => Badge.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Het nieuwste radarbeeld.
  Future<RadarImage> fetchRadar() async {
    return RadarImage.fromJson(await _apiClient.getJson('/weather/radar'));
  }

  /// Meldt een ongepaste spelersnaam.
  Future<void> reportPlayer(String playerName, {String? reason}) async {
    await _apiClient.postJson('/players/report', {
      'playerName': playerName,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
  }
}
