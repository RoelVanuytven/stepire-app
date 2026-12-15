import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/loop_instruction.dart';
import 'package:stepire_app/models/turn_type.dart';
import 'package:stepire_app/viewmodels/voice_phrases.dart';

/// Volgt je plaats langs een gekozen lus en zegt wat er komt.
///
/// Elke GPS-plaats wordt op de lijn van de lus gelegd (dichtste stukje, enkel
/// vooruit kijkend, zodat een lus die op dezelfde weg terugkomt niet in de war
/// raakt). Zo weten we hoeveel meter van de lus je al gewandeld hebt en hoe
/// ver de volgende afslag is:
///
/// * ±60 m vooraf: "Over 60 meter linksaf: Kerkstraat." (niet bij rechtdoor)
/// * ±15 m vooraf: "Nu linksaf, Kerkstraat."
/// * twee plaatsen na elkaar meer dan 40 m van de lijn: "Je bent van de lus
///   af." Terug binnen 25 m: "Je bent terug op de lus."
/// * de laatste 25 m (na minstens de helft): terug aan je vertrekpunt.
class LoopNavigator {
  LoopNavigator({
    required List<LatLng> line,
    required List<LoopInstruction> instructions,
  }) : _line = line,
       _steps = instructions,
       _cumulative = _cumulate(line);

  /// Eerste aankondiging van een afslag.
  static const double aheadMeters = 60;

  /// "Nu" afslaan.
  static const double nowMeters = 15;

  /// Zo dicht bij het einde ben je terug aan je vertrekpunt.
  static const double finishMeters = 25;

  /// Verder van de lijn = van de lus af.
  static const double offRouteMeters = 40;

  /// Weer zo dicht bij de lijn = terug op de lus.
  static const double backOnRouteMeters = 25;

  /// Zoveel plaatsen na elkaar te ver, voor we het zeggen (GPS springt soms).
  static const int offRouteFixes = 2;

  /// Zo ver vooruit zoeken we op de lijn (van de lus af: verder).
  static const double lookAheadMeters = 300;

  static const double _offRouteLookAhead = 1000;
  static const double _metersPerDegree = 111320;

  final List<LatLng> _line;
  final List<LoopInstruction> _steps;
  final List<double> _cumulative;
  final Set<int> _saidAhead = {};
  final Set<int> _saidNow = {};
  double _progress = 0;
  int _segment = 0;
  int _next = 1;
  int _farAway = 0;
  bool _finished = false;

  /// `true` als je van de lus af bent.
  bool offRoute = false;

  /// Hoeveel meter van de lus je al gewandeld hebt.
  double get progressMeters => _progress;

  /// Lengte van de lus volgens de lijn.
  double get totalMeters => _cumulative.isEmpty ? 0 : _cumulative.last;

  /// De volgende instructie, of null als er geen meer is.
  LoopInstruction? get upcoming => _next < _steps.length ? _steps[_next] : null;

  /// Meters tot de volgende instructie, of null.
  double? get metersToUpcoming {
    final LoopInstruction? step = upcoming;
    return step == null ? null : math.max(0, step.atMeters - _progress);
  }

  /// De straat van de lus waar je nu in zou moeten lopen.
  String get currentStreet => _steps.isEmpty
      ? ''
      : _steps[math.min(_next, _steps.length) - 1].streetName;

  /// Verwerkt een nieuwe plaats en geeft de zinnen die nu gezegd moeten worden.
  List<String> onPosition(LatLng here) {
    if (_line.length < 2 || _finished) return const [];
    final List<String> said = [];
    final ({int segment, double meters, double along})? match = _match(
      here,
      offRoute ? _offRouteLookAhead : lookAheadMeters,
    );
    final double limit = offRoute ? backOnRouteMeters : offRouteMeters;
    if (match == null || match.meters > limit) {
      _farAway++;
      if (!offRoute && _farAway >= offRouteFixes) {
        offRoute = true;
        said.add(VoicePhrases.offRoute(currentStreet));
      }
      return said;
    }
    _farAway = 0;
    if (offRoute) {
      offRoute = false;
      said.add(VoicePhrases.backOnRoute);
    }
    _segment = match.segment;
    _progress = math.max(_progress, match.along);
    while (_next < _steps.length - 1 &&
        _steps[_next].atMeters < _progress - 10) {
      _next++;
    }
    final String? phrase = _announce();
    if (phrase != null) said.add(phrase);
    return said;
  }

  /// De zin voor de volgende instructie, als het daar tijd voor is.
  String? _announce() {
    final LoopInstruction? step = upcoming;
    if (step == null) return null;
    final double remaining = step.atMeters - _progress;
    if (step.turn == TurnType.finish) {
      if (remaining > finishMeters || _progress < totalMeters / 2) return null;
      _finished = true;
      return VoicePhrases.finished;
    }
    if (remaining <= nowMeters) {
      if (!_saidNow.add(_next)) return null;
      _saidAhead.add(_next);
      return VoicePhrases.now(step);
    }
    if (remaining <= aheadMeters &&
        remaining > nowMeters + 10 &&
        step.turn != TurnType.straight &&
        _saidAhead.add(_next)) {
      return VoicePhrases.ahead(step, remaining);
    }
    return null;
  }

  /// Het dichtste stukje van de lijn, vanaf waar je was tot [lookAhead] verder.
  ({int segment, double meters, double along})? _match(
    LatLng here,
    double lookAhead,
  ) {
    ({int segment, double meters, double along})? best;
    for (int i = math.max(0, _segment - 2); i < _line.length - 1; i++) {
      if (_cumulative[i] > _progress + lookAhead) break;
      final ({double meters, double along}) p = _project(here, i);
      if (best == null || p.meters < best.meters) {
        best = (segment: i, meters: p.meters, along: p.along);
      }
    }
    return best;
  }

  /// Afstand tot stukje [i] en hoe ver langs de lus dat punt ligt (vlakke
  /// benadering, goed op enkele km).
  ({double meters, double along}) _project(LatLng here, int i) {
    final LatLng a = _line[i];
    final LatLng b = _line[i + 1];
    final double cos = math.cos(a.latitude * math.pi / 180);
    final double bx = (b.longitude - a.longitude) * cos * _metersPerDegree;
    final double by = (b.latitude - a.latitude) * _metersPerDegree;
    final double px = (here.longitude - a.longitude) * cos * _metersPerDegree;
    final double py = (here.latitude - a.latitude) * _metersPerDegree;
    final double length2 = bx * bx + by * by;
    final double t = length2 == 0
        ? 0
        : ((px * bx + py * by) / length2).clamp(0, 1).toDouble();
    final double meters = math.sqrt(
      math.pow(px - t * bx, 2) + math.pow(py - t * by, 2),
    );
    return (meters: meters, along: _cumulative[i] + t * math.sqrt(length2));
  }

  static List<double> _cumulate(List<LatLng> line) {
    const Distance distance = Distance();
    final List<double> cumulative = [0];
    for (int i = 0; i + 1 < line.length; i++) {
      cumulative.add(
        cumulative.last + distance.as(LengthUnit.Meter, line[i], line[i + 1]),
      );
    }
    return cumulative;
  }
}
