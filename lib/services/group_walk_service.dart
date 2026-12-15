import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/club_ranking_entry.dart';
import 'package:stepire_app/models/group_walk.dart';
import 'package:stepire_app/services/api_client.dart';

/// Groepswandelingen en de ranking van verenigingen, via de gateway.
class GroupWalkService {
  GroupWalkService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Start een groepswandeling met [groupId] (of krijgt de lopende terug).
  Future<GroupWalk> start(String groupId) async {
    return GroupWalk.fromJson(
      await _apiClient.postJson('/groups/$groupId/walks', const {}),
    );
  }

  /// "Ik wandel mee" met de [code].
  Future<GroupWalk> join(String code) async {
    return GroupWalk.fromJson(
      await _apiClient.postJson('/group-walks/join', {
        'code': code.trim().toUpperCase(),
      }),
    );
  }

  /// De groepswandeling opnieuw ophalen (wie doet mee, wie is aanwezig).
  Future<GroupWalk> fetch(String groupWalkId) async {
    return GroupWalk.fromJson(
      await _apiClient.getJson('/group-walks/$groupWalkId'),
    );
  }

  /// Je plaats van deze minuut doorgeven.
  Future<void> ping(String groupWalkId, LatLng position) async {
    await _apiClient.postJson('/group-walks/$groupWalkId/ping', {
      'lat': position.latitude,
      'lon': position.longitude,
    });
  }

  /// De groepswandeling afsluiten (enkel wie ze startte).
  Future<void> end(String groupWalkId) async {
    await _apiClient.postJson('/group-walks/$groupWalkId/end', const {});
  }

  /// De ranking van de verenigingen: op maandscore ([byEmpire] = false) of
  /// op kaartstand.
  Future<List<ClubRankingEntry>> clubRanking({bool byEmpire = false}) async {
    final List<dynamic> body = await _apiClient.getList(
      '/groups/rankings?type=${byEmpire ? 'empire' : 'month'}',
    );
    return body
        .map((item) => ClubRankingEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Een code uit een gescande QR-link halen (`stepire://groepswandeling/K7Q2MX`)
  /// of een getypte code opkuisen. Null als er geen geldige code in zit.
  static String? codeFrom(String input) {
    final String text = input.trim().toUpperCase();
    final String last = text.contains('/') ? text.split('/').last : text;
    return RegExp(r'^[A-Z0-9]{6}$').hasMatch(last) ? last : null;
  }
}
