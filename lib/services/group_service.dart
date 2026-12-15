import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/services/api_client.dart';

/// Alle aanroepen rond groepen: zoeken, aanmaken, aanpassen, verwijderen,
/// aansluiten en verlaten.
class GroupService {
  GroupService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Groepen op naam, eventueel enkel die waar je lid van bent.
  Future<List<Group>> fetchGroups({
    String query = '',
    bool mine = false,
  }) async {
    final Map<String, String> params = {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (mine) 'mine': 'true',
    };
    final String path = Uri(
      path: '/groups',
      queryParameters: params.isEmpty ? null : params,
    ).toString();
    final List<dynamic> body = await _apiClient.getList(path);
    return body
        .map((item) => Group.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Eén groep met haar leden.
  Future<Group> fetchGroup(String groupId) async {
    return Group.fromJson(await _apiClient.getJson('/groups/$groupId'));
  }

  /// Maakt een groep aan; jij wordt eigenaar en lid.
  Future<Group> createGroup({required String name, String? description}) async {
    return Group.fromJson(
      await _apiClient.postJson('/groups', _body(name, description)),
    );
  }

  /// Past naam en uitleg aan (enkel de eigenaar).
  Future<Group> updateGroup(
    String groupId, {
    required String name,
    String? description,
  }) async {
    return Group.fromJson(
      await _apiClient.putJson('/groups/$groupId', _body(name, description)),
    );
  }

  /// Verwijdert een groep (enkel de eigenaar).
  Future<void> deleteGroup(String groupId) {
    return _apiClient.delete('/groups/$groupId');
  }

  /// Sluit aan bij een groep.
  Future<Group> joinGroup(String groupId) async {
    return Group.fromJson(
      await _apiClient.postJson('/groups/$groupId/join', {}),
    );
  }

  /// Verlaat een groep.
  Future<void> leaveGroup(String groupId) {
    return _apiClient.delete('/groups/$groupId/members/me');
  }

  Map<String, dynamic> _body(String name, String? description) {
    final String text = description?.trim() ?? '';
    return {'name': name.trim(), 'description': text.isEmpty ? null : text};
  }
}
