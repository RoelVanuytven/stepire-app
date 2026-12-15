// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/treasure.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/treasure_service.dart';

/// Je schatkist van vandaag op de kaart. De server kiest de straat bij de
/// eerste vraag van de dag; daarna vragen we enkel opnieuw na een wandeling
/// (gevonden?) of na middernacht (nieuwe kist).
class TreasureViewModel extends ChangeNotifier {
  TreasureViewModel({
    required TreasureService treasureService,
    DateTime Function()? now,
  }) : _treasureService = treasureService,
       _now = now ?? DateTime.now;

  final TreasureService _treasureService;
  final DateTime Function() _now;
  LatLng? _position;
  DateTime? _askedOn;
  bool _isBusy = false;
  bool _isDisposed = false;

  /// De kist van vandaag, of null (geen nieuwe straat in de buurt of nog
  /// niet geladen).
  Treasure? treasure;

  /// De kist om op de kaart te tonen: niet gevonden en niet verlopen.
  Treasure? get visible {
    final Treasure? current = treasure;
    if (current == null || current.found) return null;
    return _now().isBefore(current.expiresAt) ? current : null;
  }

  /// Vraagt de kist rond [position] op, hoogstens één keer per dag.
  Future<void> update(LatLng position) async {
    _position = position;
    final DateTime today = _day(_now());
    if (_askedOn == today || _isBusy) return;
    await _load(position, today);
  }

  /// Opnieuw opvragen (na een wandeling: misschien gevonden).
  Future<void> reload() async {
    final LatLng? position = _position;
    if (position == null || _isBusy) return;
    await _load(position, _day(_now()));
  }

  Future<void> _load(LatLng position, DateTime today) async {
    _isBusy = true;
    try {
      treasure = await _treasureService.today(position);
      _askedOn = today;
      if (!_isDisposed) notifyListeners();
    } on ApiException {
      // Geen kist tonen; bij de volgende beweging opnieuw proberen.
    } finally {
      _isBusy = false;
    }
  }

  static DateTime _day(DateTime moment) =>
      DateTime(moment.year, moment.month, moment.day);

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
