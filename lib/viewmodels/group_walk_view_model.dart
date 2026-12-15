// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/group_walk.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_walk_service.dart';

/// Eén groepswandeling: starten, meedoen met een code, de deelnemers
/// bijwerken (om de 30 s zolang het scherm open is) en afsluiten.
class GroupWalkViewModel extends ChangeNotifier {
  GroupWalkViewModel({required GroupWalkService groupWalkService, this.walk})
    : _service = groupWalkService;

  /// Zo vaak werken we de deelnemers bij.
  static const Duration refreshEvery = Duration(seconds: 30);

  final GroupWalkService _service;
  Timer? _timer;
  bool _isDisposed = false;

  /// De groepswandeling, of null zolang ze niet gestart of gevonden is.
  GroupWalk? walk;

  /// `true` tijdens starten, meedoen of afsluiten.
  bool isBusy = false;

  /// Foutmelding van de laatste actie, of null.
  String? errorMessage;

  /// Start een groepswandeling met de groep. Geeft `true` als het lukte.
  Future<bool> start(String groupId) => _run(() => _service.start(groupId));

  /// "Ik wandel mee" met een code of een gescande link. Geeft `true` als het
  /// lukte.
  Future<bool> join(String input) {
    final String? code = GroupWalkService.codeFrom(input);
    if (code == null) {
      errorMessage = 'Een code heeft 6 letters of cijfers.';
      _notify();
      return Future.value(false);
    }
    return _run(() => _service.join(code));
  }

  /// Haalt de deelnemers opnieuw op (stil bij een fout).
  Future<void> refresh() async {
    final GroupWalk? current = walk;
    if (current == null) return;
    try {
      walk = await _service.fetch(current.groupWalkId);
      _notify();
    } on ApiException {
      // Volgende keer opnieuw.
    }
  }

  /// Sluit de groepswandeling af (enkel wie ze startte).
  Future<bool> end() async {
    final GroupWalk? current = walk;
    if (current == null) return false;
    return _run(() async {
      await _service.end(current.groupWalkId);
      return _service.fetch(current.groupWalkId);
    });
  }

  /// Werkt de deelnemers om de [refreshEvery] bij tot [stopAutoRefresh].
  void startAutoRefresh() {
    _timer?.cancel();
    _timer = Timer.periodic(refreshEvery, (_) => unawaited(refresh()));
  }

  /// Stopt het automatisch bijwerken.
  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  Future<bool> _run(Future<GroupWalk> Function() action) async {
    isBusy = true;
    errorMessage = null;
    _notify();
    try {
      walk = await action();
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      return false;
    } finally {
      isBusy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
