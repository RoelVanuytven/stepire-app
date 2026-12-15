/// De klok van een wandeling: start, pauzes en einde. De tijd van een pauze
/// telt niet mee in [elapsed].
class WalkClock {
  WalkClock({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  DateTime? _pausedAt;
  Duration _pausedTotal = Duration.zero;

  /// Wanneer de wandeling begon, of null.
  DateTime? startedAt;

  /// Wanneer de wandeling stopte, of null.
  DateTime? endedAt;

  /// `true` tijdens een pauze.
  bool get isPaused => _pausedAt != null;

  /// Gewandelde tijd, zonder pauzes.
  Duration get elapsed {
    final DateTime? start = startedAt;
    if (start == null) return Duration.zero;
    final DateTime until = _pausedAt ?? endedAt ?? _now();
    return until.difference(start) - _pausedTotal;
  }

  /// Start (of herstart) de klok.
  void start() {
    startedAt = _now();
    endedAt = null;
    _pausedAt = null;
    _pausedTotal = Duration.zero;
  }

  /// Zet de klok stil.
  void pause() => _pausedAt ??= _now();

  /// Laat de klok verder lopen na een pauze.
  void resume() {
    final DateTime? pausedAt = _pausedAt;
    if (pausedAt == null) return;
    _pausedTotal += _now().difference(pausedAt);
    _pausedAt = null;
  }

  /// Stopt de klok (een lopende pauze eindigt mee). Een tweede keer stoppen
  /// verandert niets.
  void stop() {
    resume();
    endedAt ??= _now();
  }
}
