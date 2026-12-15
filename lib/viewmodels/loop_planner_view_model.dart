// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';

/// De lusplanner: lengte kiezen (2, 4 of 6 km), de 3 beste lussen rond je
/// plaats laden en er één kiezen om op de kaart te tonen.
class LoopPlannerViewModel extends ChangeNotifier {
  LoopPlannerViewModel({required MapService mapService})
    : _mapService = mapService;

  /// De lengtes waaruit je kiest, in km.
  static const List<int> lengths = [2, 4, 6];

  final MapService _mapService;
  LatLng? _start;
  bool _isDisposed = false;

  /// Gekozen lengte in km.
  int km = 4;

  /// De lussen, de beste eerst.
  List<PlannedLoop> loops = const [];

  /// De gekozen lus (op de kaart), of null.
  PlannedLoop? selected;

  /// `true` zolang de lussen berekend worden.
  bool isLoading = false;

  /// Foutmelding, of null.
  String? errorMessage;

  /// Berekent de lussen rond [start].
  Future<void> plan(LatLng start) async {
    _start = start;
    isLoading = true;
    errorMessage = null;
    loops = const [];
    _notify();
    try {
      loops = await _mapService.fetchLoops(start, km: km);
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Kiest een andere lengte en rekent opnieuw.
  Future<void> changeLength(int value) async {
    if (value == km) return;
    km = value;
    final LatLng? start = _start;
    if (start != null) await plan(start);
  }

  /// Toont [loop] op de kaart.
  void select(PlannedLoop loop) {
    selected = loop;
    _notify();
  }

  /// Haalt de lus weer van de kaart.
  void clear() {
    selected = null;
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
