// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/walk_sort.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/walk_service.dart';

/// De toestand van de lijst met eigen wandelingen: laden, fout, leeg of
/// gevuld, met zoeken op naam en sorteren.
///
/// Zoeken gebeurt in de backend (`?q=`). Om niet bij elke letter een verzoek
/// te sturen, wachten we 300 ms tot de speler stopt met typen.
class WalksViewModel extends ChangeNotifier {
  WalksViewModel({required WalkService walkService})
    : _walkService = walkService;

  /// Hoe lang we wachten na de laatste letter voor we zoeken.
  static const Duration searchDelay = Duration(milliseconds: 300);

  final WalkService _walkService;
  Timer? _searchTimer;
  int _requestNumber = 0;
  bool _isDisposed = false;

  /// De wandelingen zoals de backend ze gaf.
  List<Walk> walks = const [];

  /// Wandelingen in de wachtrij op de gsm (zonder netwerk bewaard).
  int queuedCount = 0;

  /// `true` terwijl de lijst geladen wordt.
  bool isLoading = true;

  /// Melding als laden mislukte, anders `null`.
  String? errorMessage;

  /// De huidige zoektekst.
  String query = '';

  /// De huidige sortering.
  WalkSort sort = WalkSort.date;

  /// `true` als er geladen is en niets gevonden werd.
  bool get isEmpty => !isLoading && errorMessage == null && walks.isEmpty;

  /// `true` als er gezocht wordt (voor de juiste melding bij een lege lijst).
  bool get isSearching => query.trim().isNotEmpty;

  /// Laadt de lijst met de huidige zoektekst en sortering. Een antwoord dat
  /// binnenkomt nadat er al een nieuwer verzoek vertrok, wordt genegeerd.
  Future<void> load() async {
    final int request = ++_requestNumber;
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      final List<Walk> result = await _walkService.fetchWalks(
        query: query,
        sort: sort,
      );
      if (request != _requestNumber) return;
      walks = result;
    } on ApiException catch (error) {
      if (request != _requestNumber) return;
      errorMessage = error.message;
    }
    queuedCount = await _walkService.queuedCount();
    isLoading = false;
    _notify();
  }

  /// De speler typt in het zoekveld: zoeken na een korte pauze.
  void search(String text) {
    query = text;
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, load);
  }

  /// Andere sortering kiezen.
  Future<void> changeSort(WalkSort newSort) {
    sort = newSort;
    return load();
  }

  /// Verwijdert een wandeling en haalt ze meteen uit de lijst.
  Future<void> delete(String walkId) async {
    await _walkService.deleteWalk(walkId);
    walks = walks.where((walk) => walk.walkId != walkId).toList();
    _notify();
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
