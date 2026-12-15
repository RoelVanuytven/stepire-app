import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/walk_sort.dart';
import 'package:stepire_app/services/api_client.dart';

/// Alle aanroepen rond de eigen wandelingen: doorsturen, opzoeken, aanpassen
/// en verwijderen.
class WalkService {
  WalkService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Stuurt een opgenomen wandeling door. Geeft de bewaarde wandeling terug,
  /// met punten en straten (of `isPending` als de punten nog volgen).
  Future<Walk> createWalk({
    required DateTime startedAt,
    required DateTime endedAt,
    required List<GpsPoint> points,
    String? name,
    String? groupWalkId,
  }) async {
    final Map<String, dynamic> body = await _apiClient.postJson('/walks', {
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      'startedAt': startedAt.toUtc().toIso8601String(),
      'endedAt': endedAt.toUtc().toIso8601String(),
      'points': points.map((point) => point.toJson()).toList(),
      'groupWalkId': ?groupWalkId,
    });
    return Walk.fromJson(body);
  }

  /// De eigen wandelingen, eventueel gefilterd op naam.
  Future<List<Walk>> fetchWalks({
    String query = '',
    WalkSort sort = WalkSort.date,
  }) async {
    final Map<String, String> params = {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      'sort': sort.apiValue,
    };
    final String path = Uri(path: '/walks', queryParameters: params).toString();
    final List<dynamic> body = await _apiClient.getList(path);
    return body
        .map((item) => Walk.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Eén wandeling, met spoor.
  Future<Walk> fetchWalk(String walkId) async {
    return Walk.fromJson(await _apiClient.getJson('/walks/$walkId'));
  }

  /// Past naam en notitie aan.
  Future<Walk> updateWalk(
    String walkId, {
    required String name,
    String? note,
  }) async {
    final Map<String, dynamic> body = await _apiClient.putJson(
      '/walks/$walkId',
      {'name': name.trim(), 'note': note?.trim()},
    );
    return Walk.fromJson(body);
  }

  /// Verwijdert een wandeling. De punten blijven.
  Future<void> deleteWalk(String walkId) {
    return _apiClient.delete('/walks/$walkId');
  }
}
