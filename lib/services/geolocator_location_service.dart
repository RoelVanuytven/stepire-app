import 'dart:async';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/services/location_service.dart';

/// De plaats van de speler via het pakket `geolocator` (gps van het toestel).
///
/// Elke fout van het toestel wordt hier opgevangen: de rest van de app krijgt
/// enkel een [LocationAccess] of `null` en hoeft het pakket niet te kennen.
class GeolocatorLocationService implements LocationService {
  /// Hoe lang we op een eerste plaats wachten voor we zonder verder gaan.
  static const Duration _timeout = Duration(seconds: 12);

  /// Pas een nieuwe plaats melden na zoveel meter verplaatsing.
  static const int _distanceFilterMeters = 10;

  @override
  Future<LocationAccess> checkAccess() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.serviceOff;
      }
      return _toAccess(await Geolocator.checkPermission());
    } on Exception {
      return LocationAccess.unavailable;
    }
  }

  @override
  Future<LocationAccess> requestAccess() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.serviceOff;
      }
      return _toAccess(await Geolocator.requestPermission());
    } on Exception {
      return LocationAccess.unavailable;
    }
  }

  @override
  Future<LatLng?> currentPosition() async {
    try {
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeout),
      );
      return LatLng(position.latitude, position.longitude);
    } on Exception {
      // Geen gps-signaal of te lang gewacht: probeer de laatst gekende plaats.
      return _lastKnownPosition();
    }
  }

  @override
  Stream<LatLng> positions() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        distanceFilter: _distanceFilterMeters,
      ),
    ).map((position) => LatLng(position.latitude, position.longitude));
  }

  @override
  Future<void> openSettings() async {
    try {
      await Geolocator.openAppSettings();
    } on PlatformException {
      // Het toestel heeft geen instellingenscherm (bv. web): niets te doen.
    }
  }

  Future<LatLng?> _lastKnownPosition() async {
    try {
      final Position? position = await Geolocator.getLastKnownPosition();
      return position == null
          ? null
          : LatLng(position.latitude, position.longitude);
    } on Exception {
      return null;
    }
  }

  LocationAccess _toAccess(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      LocationPermission.denied => LocationAccess.denied,
      LocationPermission.unableToDetermine => LocationAccess.unavailable,
    };
  }
}
