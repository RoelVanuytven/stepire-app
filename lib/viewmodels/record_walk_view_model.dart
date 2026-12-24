// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/location_access.dart';
import 'package:stepire_app/models/walk_clock.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/group_walk_pinger.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/track_point_filter.dart';
import 'package:stepire_app/viewmodels/walk_streets_view_model.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';

/// Neemt een wandeling op: start, meet de plaats, toont tijd en afstand, en
/// stuurt alles naar de server bij Stoppen.
///
/// De afstand op het scherm is een schatting; de server beslist wat echt
/// meetelt (te snel, onnauwkeurig of een sprong telt daar niet).
class RecordWalkViewModel extends ChangeNotifier {
  RecordWalkViewModel({
    required WalkService walkService,
    required LocationService locationService,
    this.streets,
    this.weather,
    this.groupPinger,
    TrackPointFilter? pointFilter,
    DateTime Function()? now,
  }) : _walkService = walkService,
       _locationService = locationService,
       _clock = WalkClock(now: now),
       pointFilter = pointFilter ?? TrackPointFilter();

  /// Punten die minder nauwkeurig zijn, tellen niet mee in de afstand.
  static const double maxAccuracyMeters = 25;

  /// Een stuk tussen twee punten dat langer is, telt op de server niet mee
  /// (sprong): de gsm heeft dan onderweg geen plaats doorgegeven.
  static const double maxJumpMeters = 100;

  /// Melding als de GPS even geen plaats geeft.
  static const String gpsWarning =
      'Even geen GPS-signaal. De opname loopt door.';

  static const Distance _distance = Distance();

  final WalkService _walkService;
  final LocationService _locationService;

  /// Straten onder het spoor, huidige straat en puntenschatting (optioneel).
  final WalkStreetsViewModel? streets;

  /// Het weer van nu (optioneel).
  final WeatherNowViewModel? weather;

  /// Bij een groepswandeling: geeft om de minuut je plaats door (optioneel).
  final GroupWalkPinger? groupPinger;

  /// Privacyzone en te onnauwkeurige GPS.
  final TrackPointFilter pointFilter;
  final WalkClock _clock;
  final List<GpsPoint> _points = [];
  StreamSubscription<GpsPoint>? _subscription;
  Timer? _ticker;
  bool _newSegment = false;
  bool _isDisposed = false;

  /// Waar de opname staat.
  RecordStatus status = RecordStatus.idle;

  /// Melding bij [RecordStatus.error].
  String? errorMessage;

  /// Het spoor tot nu toe (enkel nauwkeurige punten).
  final List<LatLng> track = [];

  /// Geschatte afstand in meter.
  double distanceMeters = 0;

  /// De bewaarde wandeling, na [RecordStatus.saved].
  Walk? savedWalk;

  /// Hoe lang de opname al loopt.
  Duration get elapsed => _clock.elapsed;

  /// Waar de speler nu is, of `null` voor het eerste punt.
  LatLng? get position => track.isEmpty ? null : track.last;

  /// Aantal gemeten punten (ook de onnauwkeurige: de server beslist).
  int get pointCount => _points.length;

  /// `true` als er al iets gemeten is dat nog niet bewaard is.
  bool get hasUnsavedWalk => _points.isNotEmpty && status != RecordStatus.saved;

  /// Start de opname. Vraagt eerst toestemming als dat nog moet.
  Future<void> start() async {
    LocationAccess access = await _locationService.checkAccess();
    if (access == LocationAccess.denied) {
      access = await _locationService.requestAccess();
    }
    if (access != LocationAccess.granted) {
      _fail(access.recordMessage);
      return;
    }
    _points.clear();
    track.clear();
    distanceMeters = 0;
    missedMeters = 0;
    errorMessage = null;
    _clock.start();
    _newSegment = true;
    _startMeasuring();
  }

  /// Meters die niet meetellen omdat de gsm onderweg geen plaats doorgaf
  /// (meestal: opname stilgelegd met het scherm uit).
  double missedMeters = 0;

  /// Waar je stond bij het openen van het scherm (voor de kaart), of null.
  LatLng? startPosition;

  /// Geschatte punten tot nu (straten + weerbonus), of null zonder straten.
  int? get estimatedPoints =>
      streets?.estimatedPoints(weather?.weather?.bonus.multiplier ?? 1);

  /// Vóór de start: als je locatie al mag, de kaart op je plaats zetten en
  /// de straten en het weer daar laden. Vraagt niets aan de speler.
  Future<void> prepare() async {
    if (await _locationService.checkAccess() != LocationAccess.granted) return;
    final LatLng? here = await _locationService.currentPosition();
    if (here == null || _isDisposed) return;
    startPosition = here;
    unawaited(streets?.loadAround(here));
    unawaited(weather?.update(here));
    _notify();
  }

  /// Pauzeert de opname: geen GPS-punten en de tijd staat stil.
  void pause() {
    if (status != RecordStatus.recording) return;
    _stopMeasuring();
    _clock.pause();
    status = RecordStatus.paused;
    _notify();
  }

  /// Gaat verder na een pauze. Het stuk tussen pauze en hervatten telt niet
  /// mee voor de afstand.
  void resume() {
    if (status != RecordStatus.paused) return;
    _clock.resume();
    _newSegment = true;
    _startMeasuring();
  }

  void _startMeasuring() {
    status = RecordStatus.recording;
    _subscription = _locationService.trackPoints().listen(
      _addPoint,
      onError: (Object _) => _warn(gpsWarning),
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _notify());
    _notify();
  }

  /// Stopt de opname en stuurt de wandeling naar de server.
  Future<void> stop() async {
    _stopMeasuring();
    _clock.stop();
    if (_points.length < 2) {
      _fail('Te kort: wandel minstens een paar meter voor je stopt.');
      return;
    }
    await save();
  }

  /// Stuurt de wandeling (opnieuw) naar de server, bv. na een netwerkfout.
  Future<void> save() async {
    _clock.stop();
    status = RecordStatus.saving;
    errorMessage = null;
    _notify();
    try {
      savedWalk = await _walkService.createWalk(
        startedAt: _clock.startedAt!,
        endedAt: _clock.endedAt!,
        points: List.unmodifiable(_points),
        groupWalkId: groupPinger?.groupWalkId,
      );
      status = RecordStatus.saved;
    } on ApiException catch (error) {
      status = RecordStatus.error;
      errorMessage = error.message;
    } on Object {
      // Wat er ook misloopt: nooit op "Bewaren…" blijven hangen. De opname
      // blijft staan en de speler kan opnieuw versturen.
      status = RecordStatus.error;
      errorMessage = 'Bewaren lukte niet. Probeer opnieuw.';
    }
    _notify();
  }

  void _addPoint(GpsPoint raw) {
    final GpsPoint point = pointFilter.apply(raw);
    _points.add(point);
    if (errorMessage == gpsWarning) errorMessage = null;
    if (point.accuracyMeters > maxAccuracyMeters) return;
    final LatLng next = LatLng(point.lat, point.lon);
    if (track.isNotEmpty && !_newSegment) {
      final double step = _distance.as(LengthUnit.Meter, track.last, next);
      if (step > maxJumpMeters) {
        // De gsm gaf een hele tijd geen plaats (bv. stilgelegd met het scherm
        // uit): de server telt zo'n sprong niet mee.
        missedMeters += step;
      } else {
        distanceMeters += step;
      }
    }
    streets?.addPoint(next, newSegment: _newSegment);
    unawaited(weather?.update(next));
    groupPinger?.onPosition(next);
    _newSegment = false;
    track.add(next);
    _notify();
  }

  /// Stopt de meting. We wachten niet tot de luisteraar echt gestopt is: dat
  /// kan even duren en mag het bewaren niet ophouden.
  void _stopMeasuring() {
    _ticker?.cancel();
    _ticker = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  /// Een tijdelijke fout van de GPS: de opname loopt door, de speler ziet een
  /// melding tot er weer een goed punt binnenkomt.
  void _warn(String message) {
    errorMessage = message;
    _notify();
  }

  void _fail(String message) {
    status = RecordStatus.error;
    errorMessage = message;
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
    streets?.dispose();
    weather?.dispose();
    _ticker?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
