// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_service.dart';

/// De toestand van de groepenlijst: laden, fout, leeg of gevuld, met zoeken
/// op naam en de filter "alle groepen" of "mijn groepen".
///
/// Zoeken gebeurt in de backend (`?q=`), 300 ms na de laatste letter.
class GroupsViewModel extends ChangeNotifier {
  GroupsViewModel({required GroupService groupService})
    : _groupService = groupService;

  /// Hoe lang we wachten na de laatste letter voor we zoeken.
  static const Duration searchDelay = Duration(milliseconds: 300);

  final GroupService _groupService;
  Timer? _searchTimer;
  int _requestNumber = 0;
  bool _isDisposed = false;

  /// De groepen zoals de backend ze gaf.
  List<Group> groups = const [];

  /// `true` terwijl de lijst geladen wordt.
  bool isLoading = true;

  /// Melding als laden mislukte, anders `null`.
  String? errorMessage;

  /// De huidige zoektekst.
  String query = '';

  /// `true` = enkel de groepen waar je lid van bent.
  bool mine = false;

  /// `true` als er geladen is en niets gevonden werd.
  bool get isEmpty => !isLoading && errorMessage == null && groups.isEmpty;

  /// `true` als er gezocht wordt (voor de juiste melding bij een lege lijst).
  bool get isSearching => query.trim().isNotEmpty;

  /// Laadt de lijst. Een antwoord dat binnenkomt nadat er al een nieuwer
  /// verzoek vertrok, wordt genegeerd.
  Future<void> load() async {
    final int request = ++_requestNumber;
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      final List<Group> result = await _groupService.fetchGroups(
        query: query,
        mine: mine,
      );
      if (request != _requestNumber) return;
      groups = result;
    } on ApiException catch (error) {
      if (request != _requestNumber) return;
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// De speler typt in het zoekveld: zoeken na een korte pauze.
  void search(String text) {
    query = text;
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, load);
  }

  /// Wisselen tussen alle groepen en mijn groepen.
  Future<void> changeFilter({required bool onlyMine}) {
    mine = onlyMine;
    return load();
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
