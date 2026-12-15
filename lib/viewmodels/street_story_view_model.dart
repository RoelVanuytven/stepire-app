// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/street_story.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/story_service.dart';

/// Het straatverhaalscherm: laden, fout en het verhaal (op slot, open of
/// nog leeg).
class StreetStoryViewModel extends ChangeNotifier {
  StreetStoryViewModel({
    required StoryService storyService,
    required String streetId,
  }) : _storyService = storyService,
       streetId = streetId;

  final StoryService _storyService;
  bool _isDisposed = false;

  /// De straat.
  final String streetId;

  /// Het verhaal, of null zolang het niet geladen is.
  StreetStory? story;

  /// `true` zolang het laadt.
  bool isLoading = false;

  /// Foutmelding, of null.
  String? errorMessage;

  /// Laadt het verhaal.
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      story = await _storyService.fetchStory(streetId);
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
