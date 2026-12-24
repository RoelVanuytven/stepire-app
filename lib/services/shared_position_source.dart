// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Eén GPS-meting voor de hele app, die wisselt tussen *gewoon* (de kaart) en
/// *opnemen* (met voorgrondservice, loopt door met vergrendeld scherm).
///
/// Waarom: geolocator kent maar één meting tegelijk. Wie er een tweede vraagt,
/// krijgt de lopende terug en zijn eigen instellingen vallen stil weg. De
/// kaart luistert altijd, dus kreeg de opname de gewone meting zonder
/// voorgrondservice en stopte ze zodra het scherm uitging. Daarom stoppen we
/// hier eerst de gewone meting; de kaart krijgt intussen de punten van de
/// opname.
class SharedPositionSource {
  SharedPositionSource({
    required Stream<Position> Function() openNormal,
    required Stream<Position> Function() openTracking,
  }) : _openNormal = openNormal,
       _openTracking = openTracking;

  final Stream<Position> Function() _openNormal;
  final Stream<Position> Function() _openTracking;

  late final StreamController<Position> _normal = StreamController.broadcast(
    onListen: _update,
    onCancel: _update,
  );
  late final StreamController<Position> _tracking = StreamController.broadcast(
    onListen: _update,
    onCancel: _update,
  );

  StreamSubscription<Position>? _subscription;
  Stream<Position> Function()? _current;

  /// Plaatsen voor de kaart. Tijdens een opname: de punten van de opname.
  Stream<Position> get normal => _normal.stream;

  /// Plaatsen voor een opname. Gaat altijd voor op [normal].
  Stream<Position> get tracking => _tracking.stream;

  /// Kiest de juiste meting voor wie er nu luistert.
  void _update() {
    final Stream<Position> Function()? wanted = _tracking.hasListener
        ? _openTracking
        : _normal.hasListener
        ? _openNormal
        : null;
    if (wanted == _current) return;
    unawaited(_subscription?.cancel());
    _current = wanted;
    _subscription = wanted?.call().listen(_onPosition, onError: _onError);
  }

  void _onPosition(Position position) {
    _tracking.add(position);
    _normal.add(position);
  }

  void _onError(Object error) {
    _tracking.addError(error);
    _normal.addError(error);
  }
}
