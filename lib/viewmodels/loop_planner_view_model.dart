// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/loop_goal.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';

/// De lusplanner: zoeken op afstand (vrij, ook met een komma) of op een
/// puntendoel, de 3 beste lussen rond je plaats laden en er één kiezen om op
/// de kaart te tonen.
class LoopPlannerViewModel extends ChangeNotifier {
  LoopPlannerViewModel({required MapService mapService})
    : _mapService = mapService;

  /// Kortste lus in km.
  static const double minKm = 0.5;

  /// Langste lus in km.
  static const double maxKm = 15;

  /// Laagste puntendoel.
  static const int minGoalPoints = 10;

  /// Hoogste puntendoel.
  static const int maxGoalPoints = 3000;

  /// Snelle keuzes voor de afstand, in km.
  static const List<int> lengths = [2, 4, 6];

  /// Snelle keuzes voor het puntendoel.
  static const List<int> pointGoals = [200, 500, 1000];

  final MapService _mapService;
  LatLng? _start;
  bool _isDisposed = false;

  /// Zoeken op afstand of op punten.
  LoopGoal goal = LoopGoal.distance;

  /// Gekozen lengte in km (één decimaal).
  double km = 4;

  /// Gekozen puntendoel.
  int minPoints = 500;

  /// Waarom de ingetypte waarde niet kan, of null.
  String? inputError;

  /// De lussen, de beste eerst.
  List<PlannedLoop> loops = const [];

  /// De gekozen lus (op de kaart), of null.
  PlannedLoop? selected;

  /// `true` zolang de lussen berekend worden.
  bool isLoading = false;

  /// Foutmelding, of null.
  String? errorMessage;

  /// De gekozen waarde als tekst voor het invulveld: `3,7` of `500`.
  String get valueText =>
      goal == LoopGoal.distance ? Formatters.decimal(km) : '$minPoints';

  /// Haalt geen enkele lus het puntendoel? Dan tonen we de lussen met de
  /// meeste punten, met hoeveel er ontbreekt.
  bool get noLoopReachesGoal =>
      goal == LoopGoal.points &&
      loops.isNotEmpty &&
      loops.every((loop) => !reachesGoal(loop));

  /// Haalt [loop] het puntendoel? Bij zoeken op afstand altijd `true`.
  bool reachesGoal(PlannedLoop loop) =>
      goal != LoopGoal.points || loop.expectedPoints >= minPoints;

  /// Berekent de lussen rond [start].
  Future<void> plan(LatLng start) async {
    _start = start;
    isLoading = true;
    errorMessage = null;
    loops = const [];
    _notify();
    try {
      loops = goal == LoopGoal.points
          ? await _mapService.fetchLoops(start, minPoints: minPoints)
          : await _mapService.fetchLoops(start, km: km);
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Zoekt voortaan op afstand of op punten en rekent opnieuw.
  Future<void> changeGoal(LoopGoal value) async {
    if (value == goal) return;
    goal = value;
    inputError = null;
    await _replan();
  }

  /// Snelle keuze: een lus van [value] km.
  Future<void> changeLength(int value) async {
    if (goal == LoopGoal.distance && value == km) return;
    goal = LoopGoal.distance;
    km = value.toDouble();
    inputError = null;
    await _replan();
  }

  /// Snelle keuze: minstens [value] punten.
  Future<void> changePointsGoal(int value) async {
    if (goal == LoopGoal.points && value == minPoints) return;
    goal = LoopGoal.points;
    minPoints = value;
    inputError = null;
    await _replan();
  }

  /// Leest wat de speler typte: km (`3,7` of `3.7`) of een aantal punten.
  /// Klopt het, dan wordt opnieuw gerekend; anders staat de reden in
  /// [inputError].
  Future<void> submit(String text) async {
    final double? value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (goal == LoopGoal.distance) {
      if (value == null || value < minKm || value > maxKm) {
        _reject('Kies een afstand tussen 0,5 en 15 km.');
        return;
      }
      km = (value * 10).round() / 10;
    } else {
      if (value == null || value < minGoalPoints || value > maxGoalPoints) {
        _reject('Kies tussen $minGoalPoints en $maxGoalPoints punten.');
        return;
      }
      minPoints = value.round();
    }
    inputError = null;
    await _replan();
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

  void _reject(String message) {
    inputError = message;
    _notify();
  }

  Future<void> _replan() async {
    final LatLng? start = _start;
    if (start != null) {
      await plan(start);
    } else {
      _notify();
    }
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
