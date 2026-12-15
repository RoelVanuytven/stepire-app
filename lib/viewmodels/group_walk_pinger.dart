import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_walk_service.dart';

/// Geeft tijdens een groepswandeling om de minuut je plaats door, zodat de
/// server ziet met wie je samen wandelt (aanwezigheid voor de groepsbonus).
/// Een mislukte ping is geen probleem: de volgende minuut volgt er een.
class GroupWalkPinger {
  GroupWalkPinger({
    required GroupWalkService groupWalkService,
    required this.groupWalkId,
    DateTime Function()? now,
  }) : _service = groupWalkService,
       _now = now ?? DateTime.now;

  /// Om de zoveel tijd een plaats.
  static const Duration interval = Duration(minutes: 1);

  final GroupWalkService _service;
  final DateTime Function() _now;
  DateTime? _lastPing;

  /// De groepswandeling.
  final String groupWalkId;

  /// Een nieuwe plaats van de opname; stuurt ze door als de vorige ping een
  /// minuut geleden is.
  void onPosition(LatLng position) {
    final DateTime now = _now();
    final DateTime? last = _lastPing;
    if (last != null && now.difference(last) < interval) return;
    _lastPing = now;
    unawaited(_send(position));
  }

  Future<void> _send(LatLng position) async {
    try {
      await _service.ping(groupWalkId, position);
    } on ApiException {
      // De volgende minuut opnieuw.
    }
  }
}
