// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/models/privacy_zone.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/privacy_zone_store.dart';

/// Je privacyzone instellen op je huidige plaats (bij je thuis) of wissen.
class PrivacyZoneViewModel extends ChangeNotifier {
  PrivacyZoneViewModel({
    required PrivacyZoneStore store,
    required LocationService locationService,
  }) : _store = store,
       _locationService = locationService;

  final PrivacyZoneStore _store;
  final LocationService _locationService;
  bool _isDisposed = false;

  /// De zone, of null.
  PrivacyZone? zone;

  /// `true` terwijl we je plaats zoeken.
  bool isBusy = false;

  /// Melding, of null.
  String? message;

  /// Laadt de bewaarde zone.
  Future<void> load() async {
    zone = await _store.load();
    _notify();
  }

  /// Zet de zone op je huidige plaats.
  Future<void> setHere() async {
    isBusy = true;
    message = null;
    _notify();
    final LocationAccess access = await _locationService.requestAccess();
    final LatLng? here = access == LocationAccess.granted
        ? await _locationService.currentPosition()
        : null;
    if (here == null) {
      message =
          'Je plaats is niet gekend. Sta je locatie toe en probeer opnieuw.';
    } else {
      zone = PrivacyZone(center: here);
      await _store.save(zone!);
    }
    isBusy = false;
    _notify();
  }

  /// Wist de zone.
  Future<void> clear() async {
    await _store.clear();
    zone = null;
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
