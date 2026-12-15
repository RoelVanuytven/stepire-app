// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/radar_image.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/game_service.dart';

/// Het radarbeeld op de kaart aan- of uitzetten. Bij aanzetten halen we het
/// nieuwste beeld op.
class RadarViewModel extends ChangeNotifier {
  RadarViewModel({required GameService gameService})
    : _gameService = gameService;

  final GameService _gameService;
  bool _isDisposed = false;

  /// Het getoonde radarbeeld, of null (uit).
  RadarImage? radar;

  /// Foutmelding van de laatste poging, of null.
  String? errorMessage;

  /// Staat de radar aan?
  bool get isOn => radar != null;

  /// Zet de radar aan (nieuwste beeld) of uit.
  Future<void> toggle() async {
    if (isOn) {
      radar = null;
      _notify();
      return;
    }
    errorMessage = null;
    try {
      radar = await _gameService.fetchRadar();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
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
