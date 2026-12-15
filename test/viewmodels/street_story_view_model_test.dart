import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stepire_app/models/street_story.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/story_service.dart';
import 'package:stepire_app/viewmodels/street_story_view_model.dart';

import '../helpers/test_app.dart';
import '../helpers/test_data.dart';

void main() {
  StreetStoryViewModel viewModel(http.Response response, List<String> paths) {
    return StreetStoryViewModel(
      storyService: StoryService(
        apiClient: ApiClient(
          httpClient: MockClient((request) async {
            paths.add(request.url.path);
            return response;
          }),
          baseUrl: 'http://test',
        ),
      ),
      streetId: 'balen-olmen-sint-jansstraat',
    );
  }

  test('laadt het verhaal van de straat', () async {
    final List<String> paths = [];
    final StreetStoryViewModel vm = viewModel(
      utf8Response(testStoryUnlockedJson),
      paths,
    );

    await vm.load();

    expect(paths.single, '/map/streets/balen-olmen-sint-jansstraat/story');
    expect(vm.story!.status, StoryStatus.unlocked);
    expect(vm.isLoading, isFalse);
    expect(vm.errorMessage, isNull);
  });

  test('een fout van de server wordt een melding', () async {
    final StreetStoryViewModel vm = viewModel(
      utf8Response(
        '{"status":404,"code":"STREET_NOT_FOUND","message":"Deze straat bestaat niet"}',
        404,
      ),
      [],
    );

    await vm.load();

    expect(vm.story, isNull);
    expect(vm.errorMessage, 'Deze straat bestaat niet');
  });
}
