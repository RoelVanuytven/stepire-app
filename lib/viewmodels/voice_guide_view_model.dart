// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/voice_service.dart';
import 'package:stepire_app/viewmodels/loop_navigator.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/viewmodels/voice_phrases.dart';

/// De gesproken route tijdens het opnemen, zodat je gsm in je zak kan blijven.
///
/// Luistert naar de opname (zoals de vaste melding) en zegt:
/// * met een gekozen lus: de afslagen, van de lus af / terug op de lus, en
///   terug aan je vertrekpunt ([LoopNavigator]);
/// * altijd: start, pauze, elke volle kilometer met de puntenschatting, en
///   een straat die je voor 90% gewandeld hebt (+25%).
///
/// Staat standaard aan met een lus en uit zonder; de knop in
/// `VoiceGuideBarWidget` zet het aan of uit. Zinnen worden na elkaar gezegd.
class VoiceGuideViewModel extends ChangeNotifier {
  VoiceGuideViewModel({
    required RecordWalkViewModel viewModel,
    required VoiceService voice,
    PlannedLoop? loop,
    bool? enabled,
  }) : _viewModel = viewModel,
       _voice = voice,
       _loop = loop,
       navigator = loop == null || loop.instructions.isEmpty
           ? null
           : LoopNavigator(line: loop.line, instructions: loop.instructions),
       enabled = enabled ?? loop != null;

  final RecordWalkViewModel _viewModel;
  final VoiceService _voice;
  final PlannedLoop? _loop;

  /// Volgt de lus, of null zonder lus (of zonder instructies van de server).
  final LoopNavigator? navigator;

  /// `true` als de spraak aan staat.
  bool enabled;

  final Set<String> _fullStreets = {};
  RecordStatus _status = RecordStatus.idle;
  int _trackLength = 0;
  int _kilometers = 0;
  String? _banner;
  Future<void> _speaking = Future<void>.value();
  bool _started = false;
  bool _isDisposed = false;

  /// Tekst voor de balk ("Over 60 m linksaf · Kerkstraat"), of null.
  String? get banner => _banner;

  /// Begint te luisteren naar de opname.
  void start() {
    if (_started) return;
    _started = true;
    _banner = _bannerText();
    _viewModel.addListener(_onChanged);
  }

  /// Zet de spraak aan of uit.
  void toggle() {
    enabled = !enabled;
    if (enabled) {
      _say(VoicePhrases.voiceOn);
    } else {
      unawaited(_voice.stop());
    }
    notifyListeners();
  }

  void _onChanged() {
    for (final String phrase in [..._statusPhrases(), ..._positionPhrases()]) {
      _say(phrase);
    }
    final String? banner = _bannerText();
    if (banner != _banner && !_isDisposed) {
      _banner = banner;
      notifyListeners();
    }
  }

  List<String> _statusPhrases() {
    final RecordStatus status = _viewModel.status;
    if (status == _status) return const [];
    final RecordStatus before = _status;
    _status = status;
    if (status == RecordStatus.paused) return const [VoicePhrases.paused];
    if (status != RecordStatus.recording) return const [];
    if (before == RecordStatus.paused) return const [VoicePhrases.resumed];
    _trackLength = 0;
    _kilometers = 0;
    final PlannedLoop? loop = _loop;
    if (loop == null) return const [VoicePhrases.started];
    return [VoicePhrases.loopStarted(loop.lengthMeters, _firstStreet(loop))];
  }

  List<String> _positionPhrases() {
    final RecordWalkViewModel vm = _viewModel;
    if (vm.status != RecordStatus.recording ||
        vm.track.length <= _trackLength) {
      return const [];
    }
    _trackLength = vm.track.length;
    final List<String> said = [...?navigator?.onPosition(vm.track.last)];
    final int km = vm.distanceMeters ~/ 1000;
    if (km > _kilometers) {
      _kilometers = km;
      said.add(VoicePhrases.kilometer(km, vm.estimatedPoints));
    }
    final Street? street = vm.streets?.currentStreet;
    if (street != null &&
        vm.streets!.currentCoveragePercent >= 90 &&
        _fullStreets.add(street.streetId)) {
      said.add(VoicePhrases.streetAlmostDone(street.name));
    }
    return said;
  }

  String? _bannerText() {
    final LoopNavigator? nav = navigator;
    final PlannedLoop? loop = _loop;
    if (nav == null || loop == null) return null;
    if (nav.offRoute) return VoicePhrases.offRouteBanner(nav.currentStreet);
    if (_viewModel.status == RecordStatus.idle) {
      return VoicePhrases.departBanner(_firstStreet(loop));
    }
    final double? meters = nav.metersToUpcoming;
    final step = nav.upcoming;
    if (step == null || meters == null) return null;
    return VoicePhrases.banner(step, meters);
  }

  static String _firstStreet(PlannedLoop loop) {
    if (loop.instructions.isNotEmpty) return loop.instructions.first.streetName;
    return loop.streetNames.isEmpty ? '' : loop.streetNames.first;
  }

  /// Zegt een zin na de vorige; een fout van de spraakmotor stopt de opname
  /// nooit.
  void _say(String text) {
    if (!enabled || _isDisposed) return;
    _speaking = _speaking
        .then((_) => enabled && !_isDisposed ? _voice.speak(text) : null)
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_started) _viewModel.removeListener(_onChanged);
    unawaited(_voice.stop().catchError((Object _) {}));
    super.dispose();
  }
}
