// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/viewmodels/map_status.dart';
import 'package:stepire_app/viewmodels/municipality_search_view_model.dart';

/// De toestand van het kaartscherm: mag de app de plaats gebruiken, waar is
/// de speler, welke straten zijn geladen en loopt er nog iets.
///
/// De straten worden geladen in ringen rond een punt: eerst het vak waarin
/// het punt ligt, dan de vakken errond. Zo ziet de speler meteen zijn eigen
/// buurt en vult de rest zich daarna aan. Een vak wordt maar één keer
/// opgehaald.
class MapViewModel extends ChangeNotifier {
  MapViewModel({
    required MapService mapService,
    required LocationService locationService,
  }) : _mapService = mapService,
       _locationService = locationService;

  final MapService _mapService;
  final LocationService _locationService;

  final Map<String, Street> _streets = {};
  final Set<MapTile> _loadedTiles = {};
  StreamSubscription<LatLng>? _positionSubscription;
  MapTile? _centerTile;
  int _loadRun = 0;
  bool _isDisposed = false;

  /// De toestand van het scherm.
  MapStatus status = MapStatus.starting;

  /// Mag de app de plaats van de speler gebruiken?
  LocationAccess access = LocationAccess.denied;

  /// Waar de speler is, of `null` als we dat niet weten.
  LatLng? playerPosition;

  /// Waar de kaart moet openen.
  LatLng center = MapConfig.fallbackCenter;

  /// Alle gemeenten (heel België; [Municipality.loaded] zegt of de straten
  /// er al zijn).
  List<Municipality> municipalities = const [];

  /// Vakken waar de server nog een gemeente moet inladen (sinds 0.17.0); ze
  /// worden bij elke verplaatsing of "Opnieuw proberen" opnieuw gevraagd.
  final Set<MapTile> _incompleteTiles = {};

  /// `true` als een deel van de kaart hier nog ingeladen wordt.
  bool get isMapStillLoading => _incompleteTiles.isNotEmpty;

  /// Gemeenten voor de zoeker: met zoektekst de treffers, zonder de
  /// ingeladen gemeenten het dichtst bij de speler of de kaart.
  List<Municipality> searchMunicipalities(String query) {
    return MunicipalitySearchViewModel(
      municipalities,
    ).search(query, near: playerPosition ?? center);
  }

  /// `true` terwijl er straten opgehaald worden.
  bool isLoadingStreets = false;

  /// `true` als een deel van de straten niet opgehaald kon worden.
  bool hasLoadError = false;

  /// Melding bij [MapStatus.error] of bij [hasLoadError].
  String? errorMessage;

  /// Alle straten die tot nu toe geladen zijn.
  List<Street> get streets => _streets.values.toList(growable: false);

  /// `true` als alles geladen is en er hier geen enkele straat ligt: de
  /// speler staat buiten het speelgebied.
  bool get isEmptyHere {
    return status == MapStatus.ready &&
        !isLoadingStreets &&
        !hasLoadError &&
        _streets.isEmpty;
  }

  /// De naam van een deelgemeente, of `null` als we ze niet kennen.
  String? districtName(String districtId) {
    for (final Municipality municipality in municipalities) {
      for (final district in municipality.districts) {
        if (district.districtId == districtId) {
          return district.name;
        }
      }
    }
    return null;
  }

  /// Opent de kaart. Heeft de app al toestemming, dan zoeken we de speler;
  /// kan ze die nog krijgen, dan tonen we eerst de uitleg.
  Future<void> start() async {
    _setStatus(MapStatus.starting);
    access = await _locationService.checkAccess();
    switch (access) {
      case LocationAccess.granted:
        await _locateAndOpen();
      case LocationAccess.denied || LocationAccess.deniedForever:
        _setStatus(MapStatus.needsPermission);
      case LocationAccess.serviceOff || LocationAccess.unavailable:
        await _open(null);
    }
  }

  /// De speler tikte op "Locatie toestaan": toon de vraag van Android. Bij
  /// een nee openen we de kaart zonder plaats.
  Future<void> allowLocation() async {
    access = await _locationService.requestAccess();
    if (access == LocationAccess.granted) {
      await _locateAndOpen();
    } else {
      await _open(null);
    }
  }

  /// De speler wil (nu) geen plaats delen: open de kaart op een gemeente.
  Future<void> continueWithoutLocation() => _open(null);

  /// Opent de instellingen van het toestel om de toestemming alsnog te geven.
  Future<void> openLocationSettings() => _locationService.openSettings();

  /// Laadt de straten rond [position], ring per ring. Start er intussen een
  /// nieuwe opdracht (de speler springt naar een andere plaats), dan stopt
  /// deze na de lopende ring.
  Future<void> loadAround(LatLng position) async {
    final int run = ++_loadRun;
    final MapTile centerTile = MapTile.containing(position);
    _centerTile = centerTile;
    hasLoadError = false;
    for (int ring = 0; ring <= MapConfig.maxRing; ring++) {
      final List<MapTile> missing = centerTile
          .ring(ring)
          .where((tile) => !_loadedTiles.contains(tile))
          .toList();
      if (missing.isEmpty) {
        continue;
      }
      isLoadingStreets = true;
      _notify();
      await Future.wait(missing.map(_loadTile));
      if (run != _loadRun || _isDisposed) {
        return;
      }
      _notify();
    }
    isLoadingStreets = false;
    _notify();
  }

  /// De speler versleepte de kaart: laad bij als het midden in een ander vak
  /// terechtkwam.
  void onMapMoved(LatLng mapCenter) {
    if (MapTile.containing(mapCenter) != _centerTile) {
      unawaited(loadAround(mapCenter));
    }
  }

  /// Laadt alle straten opnieuw, bv. na een wandeling: de eigenaars en hun
  /// kleuren kunnen veranderd zijn.
  Future<void> reloadStreets() async {
    if (status != MapStatus.ready) return;
    _streets.clear();
    _loadedTiles.clear();
    _incompleteTiles.clear();
    await retryStreets();
  }

  /// Probeert de vakken die mislukten opnieuw.
  Future<void> retryStreets() {
    final MapTile? tile = _centerTile;
    return loadAround(
      tile == null
          ? center
          : LatLng(
              (tile.y + 0.5) * MapTile.latSize,
              (tile.x + 0.5) * MapTile.lonSize,
            ),
    );
  }

  Future<void> _locateAndOpen() async {
    final LatLng? position = await _locationService.currentPosition();
    playerPosition = position;
    // Niet wachten op het stoppen van de vorige luisteraar: dat mag de kaart
    // niet ophouden.
    unawaited(_positionSubscription?.cancel());
    _positionSubscription = _locationService.positions().listen((position) {
      playerPosition = position;
      _notify();
    }, onError: (Object _) {});
    await _open(position);
  }

  /// Haalt de gemeenten op, kiest waar de kaart opent en laadt de straten.
  Future<void> _open(LatLng? position) async {
    try {
      municipalities = await _mapService.fetchMunicipalities();
    } on ApiException catch (error) {
      errorMessage = error.message;
      _setStatus(MapStatus.error);
      return;
    }
    // Zonder plaats: het thuisgebied (Balen, Mol, Geel), niet de eerste
    // gemeente van België op naam.
    center = position ?? MapConfig.fallbackCenter;
    _setStatus(MapStatus.ready);
    await loadAround(center);
  }

  /// Haalt één vak op. Een fout stopt de andere vakken niet: we onthouden
  /// enkel dat er iets ontbreekt.
  Future<void> _loadTile(MapTile tile) async {
    try {
      final found = await _mapService.fetchStreetsWithCoverage(tile.bounds);
      for (final Street street in found.streets) {
        _streets[street.streetId] = street;
      }
      if (found.complete) {
        _loadedTiles.add(tile);
        _incompleteTiles.remove(tile);
      } else {
        _incompleteTiles.add(tile);
      }
    } on ApiException catch (error) {
      hasLoadError = true;
      errorMessage = error.message;
    }
  }

  void _setStatus(MapStatus newStatus) {
    status = newStatus;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_positionSubscription?.cancel());
    super.dispose();
  }
}
