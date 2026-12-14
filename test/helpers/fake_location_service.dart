import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/services/location_service.dart';

/// Nagemaakte locatiedienst voor tests: jij bepaalt wat het toestel
/// antwoordt, en via [moveTo] laat je de speler wandelen.
class FakeLocationService implements LocationService {
  FakeLocationService({
    this.access = LocationAccess.granted,
    LocationAccess? accessAfterRequest,
    this.position,
  }) : accessAfterRequest = accessAfterRequest ?? access;

  /// Wat [checkAccess] antwoordt.
  LocationAccess access;

  /// Wat de speler antwoordt op de vraag van Android.
  LocationAccess accessAfterRequest;

  /// Waar de speler is.
  LatLng? position;

  /// Hoe vaak de vraag van Android getoond werd.
  int requestCount = 0;

  /// Hoe vaak de instellingen geopend werden.
  int settingsOpened = 0;

  final StreamController<LatLng> _moves = StreamController.broadcast();

  /// Laat de speler naar [newPosition] wandelen.
  void moveTo(LatLng newPosition) {
    position = newPosition;
    _moves.add(newPosition);
  }

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async {
    requestCount++;
    access = accessAfterRequest;
    return access;
  }

  @override
  Future<LatLng?> currentPosition() async => position;

  @override
  Stream<LatLng> positions() => _moves.stream;

  @override
  Future<void> openSettings() async {
    settingsOpened++;
  }
}
