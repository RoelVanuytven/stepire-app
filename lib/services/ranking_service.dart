import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:stepire_app/services/api_client.dart';

/// De aanroep voor de rankings.
class RankingService {
  RankingService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// De ranking van een straat, deelgemeente of gemeente (hoogstens 100
  /// spelers), eventueel gefilterd op spelersnaam.
  Future<List<RankingEntry>> fetchRanking({
    required RankingLevel level,
    required String areaId,
    RankingType type = RankingType.empire,
    String query = '',
  }) async {
    final Map<String, String> params = {
      'type': type.apiValue,
      if (query.trim().isNotEmpty) 'q': query.trim(),
    };
    final String path = Uri(
      pathSegments: ['rankings', level.apiValue, areaId],
      queryParameters: params,
    ).toString();
    final List<dynamic> body = await _apiClient.getList('/$path');
    return body
        .map((item) => RankingEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
