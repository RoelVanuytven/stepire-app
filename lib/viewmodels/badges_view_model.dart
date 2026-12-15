// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/badge.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/game_service.dart';

/// Je badges voor het profiel: laden, fout, leeg en gevuld.
class BadgesViewModel extends ChangeNotifier {
  BadgesViewModel({required GameService gameService})
    : _gameService = gameService;

  final GameService _gameService;
  bool _isDisposed = false;

  /// De badges.
  List<Badge> badges = const [];

  /// `true` zolang ze laden.
  bool isLoading = false;

  /// Foutmelding, of null.
  String? errorMessage;

  /// Aantal behaalde badges.
  int get earnedCount => badges.where((badge) => badge.isEarned).length;

  /// Laadt de badges.
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      badges = await _gameService.fetchBadges();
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
