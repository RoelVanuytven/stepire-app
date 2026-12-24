// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/services/walk_service.dart';

/// Verstuurt de wachtrij van wandelingen zonder netwerk: meteen bij het
/// openen van de app en daarna om de [interval]. Na een geslaagde verzending
/// roept het [onSent] op (kaart en lijsten bijwerken).
class WalkQueueViewModel extends ChangeNotifier {
  WalkQueueViewModel({required WalkService walkService, this.onSent})
    : _walkService = walkService;

  /// Zo vaak proberen we opnieuw.
  static const Duration interval = Duration(minutes: 2);

  final WalkService _walkService;
  Timer? _timer;
  bool _isSending = false;
  bool _isDisposed = false;

  /// Na een geslaagde verzending.
  final VoidCallback? onSent;

  /// Aantal wandelingen in de wachtrij.
  int queuedCount = 0;

  /// Start: meteen proberen en daarna om de [interval].
  void start() {
    unawaited(sendNow());
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => unawaited(sendNow()));
  }

  /// Probeert de wachtrij nu te versturen.
  Future<void> sendNow() async {
    if (_isSending) return;
    _isSending = true;
    try {
      final int sent = await _walkService.sendQueued();
      queuedCount = await _walkService.queuedCount();
      if (sent > 0) onSent?.call();
      if (!_isDisposed) notifyListeners();
    } on Object {
      // Wat er ook misloopt (bv. de opslag van de gsm): over twee minuten
      // opnieuw, de wachtrij blijft staan.
    } finally {
      _isSending = false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
