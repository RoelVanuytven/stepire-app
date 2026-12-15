import 'package:stepire_app/models/street_story.dart';
import 'package:stepire_app/services/api_client.dart';

/// Straatverhalen: lezen en zelf voorstellen naar wie of wat een straat
/// genoemd is, via de gateway.
class StoryService {
  StoryService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Het verhaal van een straat (op slot zolang je er niet wandelde).
  Future<StreetStory> fetchStory(String streetId) async {
    final String id = Uri.encodeComponent(streetId);
    return StreetStory.fromJson(
      await _apiClient.getJson('/map/streets/$id/story'),
    );
  }

  /// Een voorstel; een beheerder keurt het goed of af.
  Future<void> suggest(
    String streetId, {
    required String namedAfter,
    String? wikidataId,
    String? note,
  }) async {
    final String id = Uri.encodeComponent(streetId);
    await _apiClient.postJson('/map/streets/$id/story-suggestions', {
      'namedAfter': namedAfter.trim(),
      if (wikidataId != null && wikidataId.trim().isNotEmpty)
        'wikidataId': wikidataId.trim(),
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }
}
