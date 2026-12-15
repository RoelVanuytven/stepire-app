// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/club_ranking_entry.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_walk_service.dart';

/// De ranking van de verenigingen: op maandscore of op kaartstand, met laden,
/// fout, leeg en gevuld.
class ClubRankingViewModel extends ChangeNotifier {
  ClubRankingViewModel({required GroupWalkService groupWalkService})
    : _service = groupWalkService;

  final GroupWalkService _service;
  bool _isDisposed = false;

  /// De verenigingen, de beste eerst.
  List<ClubRankingEntry> entries = const [];

  /// `true` = op kaartstand, `false` = op maandscore.
  bool byEmpire = false;

  /// `true` zolang de ranking geladen wordt.
  bool isLoading = false;

  /// Foutmelding, of null.
  String? errorMessage;

  /// Laadt de ranking (opnieuw).
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      entries = await _service.clubRanking(byEmpire: byEmpire);
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Kiest maandscore of kaartstand en laadt opnieuw.
  Future<void> sortByEmpire(bool value) async {
    if (byEmpire == value) return;
    byEmpire = value;
    await load();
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
