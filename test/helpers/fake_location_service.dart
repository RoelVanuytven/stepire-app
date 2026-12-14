import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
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
  final StreamController<GpsPoint> _track = StreamController.broadcast();

  /// `true` zolang er iemand naar [trackPoints] luistert (een opname loopt).
  bool get isTracking => _track.hasListener;

  /// Geeft een meting door aan een lopende opname.
  void emitTrackPoint(GpsPoint point) {
    _track.add(point);
  }

  /// Laat de speler naar [newPosition] wandelen.
  /// Laat de GPS even een fout geven, zoals bij een verloren signaal.
  void emitTrackError() {
    _track.addError(Exception('geen signaal'));
  }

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
  Stream<GpsPoint> trackPoints() => _track.stream;

  @override
  Future<void> openSettings() async {
    settingsOpened++;
  }
}
