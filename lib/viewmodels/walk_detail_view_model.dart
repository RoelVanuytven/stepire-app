// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/walk_service.dart';

/// De toestand van het scherm met één wandeling: laden, fout of de
/// wandeling, en verwijderen.
class WalkDetailViewModel extends ChangeNotifier {
  WalkDetailViewModel({required WalkService walkService, required this.walkId})
    : _walkService = walkService;

  final WalkService _walkService;
  bool _isDisposed = false;

  /// De wandeling die getoond wordt.
  final String walkId;

  /// De wandeling, zodra ze geladen is.
  Walk? walk;

  /// `true` terwijl de wandeling geladen wordt.
  bool isLoading = true;

  /// Melding als laden mislukte.
  String? errorMessage;

  /// Laadt de wandeling met haar spoor.
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      walk = await _walkService.fetchWalk(walkId);
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Toont de wandeling na het aanpassen.
  void replace(Walk updated) {
    walk = updated;
    _notify();
  }

  /// Verwijdert de wandeling. Een fout gaat door naar het scherm.
  Future<void> delete() => _walkService.deleteWalk(walkId);

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
