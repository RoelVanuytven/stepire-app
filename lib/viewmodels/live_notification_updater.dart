// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/services/recording_notification_service.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';

/// Houdt de vaste melding van de opname bij: "2,3 km · ongeveer 184 punten".
/// Werkt de melding enkel bij als de tekst verandert (dus niet bij elk
/// GPS-punt) en haalt ze weg zodra de opname voorbij is.
class LiveNotificationUpdater {
  LiveNotificationUpdater({
    required RecordWalkViewModel viewModel,
    required RecordingNotificationService service,
  }) : _viewModel = viewModel,
       _service = service;

  final RecordWalkViewModel _viewModel;
  final RecordingNotificationService _service;
  String? _lastText;
  bool _started = false;

  /// Begint te luisteren naar de opname.
  void start() {
    if (_started) return;
    _started = true;
    _viewModel.addListener(_onChanged);
  }

  /// De tekst voor een opname, of null als er niets te tonen is.
  static String? textFor(RecordStatus status, double meters, int? points) {
    if (status != RecordStatus.recording && status != RecordStatus.paused) {
      return null;
    }
    final StringBuffer text = StringBuffer();
    if (status == RecordStatus.paused) text.write('Gepauzeerd · ');
    text.write(Formatters.distance(meters));
    if (points != null) text.write(' · ongeveer $points punten');
    return text.toString();
  }

  void _onChanged() {
    final String? text = textFor(
      _viewModel.status,
      _viewModel.distanceMeters,
      _viewModel.estimatedPoints,
    );
    if (text == null) {
      if (_lastText != null) {
        _lastText = null;
        unawaited(_service.clear());
      }
      return;
    }
    if (text == _lastText) return;
    _lastText = text;
    unawaited(_service.show(text));
  }

  /// Stopt met luisteren.
  void dispose() {
    if (_started) _viewModel.removeListener(_onChanged);
    if (_lastText != null) unawaited(_service.clear());
  }
}
