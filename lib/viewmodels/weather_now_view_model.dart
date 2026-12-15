// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/weather_now.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/weather_service.dart';

/// Houdt het weer van nu bij voor de kaart en het opnamescherm. Vraagt het
/// hoogstens om de [refreshEvery] opnieuw op, zodat de server niet bij elk
/// GPS-punt een vraag krijgt. Lukt het niet, dan blijft het laatste weer
/// staan (of niets).
class WeatherNowViewModel extends ChangeNotifier {
  WeatherNowViewModel({
    required WeatherService weatherService,
    DateTime Function()? now,
  }) : _weatherService = weatherService,
       _now = now ?? DateTime.now;

  /// Zo vaak vragen we het weer hoogstens opnieuw op.
  static const Duration refreshEvery = Duration(minutes: 10);

  final WeatherService _weatherService;
  final DateTime Function() _now;
  DateTime? _askedAt;
  bool _isDisposed = false;

  /// Het laatst gekende weer, of null.
  WeatherNow? weather;

  /// Vraagt het weer op [position] op, tenzij dat minder dan [refreshEvery]
  /// geleden al gebeurde.
  Future<void> update(LatLng position) async {
    final DateTime now = _now();
    final DateTime? askedAt = _askedAt;
    if (askedAt != null && now.difference(askedAt) < refreshEvery) return;
    _askedAt = now;
    try {
      weather = await _weatherService.now(position);
      if (!_isDisposed) notifyListeners();
    } on ApiException {
      _askedAt = null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
