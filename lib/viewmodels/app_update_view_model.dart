// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/config/update_config.dart';
import 'package:stepire_app/models/app_version.dart';
import 'package:stepire_app/models/install_progress.dart';
import 'package:stepire_app/services/app_update_service.dart';

/// Houdt de app up-to-date: kijkt bij het starten en bij het terugkeren naar
/// de app (hoogstens om de [UpdateConfig.checkInterval]) of er een nieuwere
/// test-APK is, en installeert die. Een verplichte update kan je niet
/// overslaan; een gewone wel ("Later").
///
/// Kleine aanpassingen komen via Shorebird zonder dit scherm binnen; dit
/// vangt de rest op (nieuwe plugins, rechten, Flutter-versie).
class AppUpdateViewModel extends ChangeNotifier {
  AppUpdateViewModel({
    required AppUpdateService service,
    this.installedBuild = UpdateConfig.appBuild,
    DateTime Function()? clock,
  }) : _service = service,
       _clock = clock ?? DateTime.now;

  final AppUpdateService _service;
  final DateTime Function() _clock;
  DateTime? _lastCheck;
  StreamSubscription<InstallProgress>? _install;
  bool _isDisposed = false;

  /// Buildnummer van deze app; 0 = lokale build, dan kijken we niet.
  final int installedBuild;

  /// De nieuwere versie, of null.
  AppVersion? available;

  /// Gekozen voor "Later" (enkel bij een gewone update).
  bool isPostponed = false;

  /// Waar het bijwerken staat, of null als het nog niet gestart is.
  InstallStep? step;

  /// Voortgang van de download (0–100).
  int? percent;

  /// Wat er misging, of null.
  InstallProblem? problem;

  /// Moet deze versie verplicht bijgewerkt worden?
  bool get isRequired => available?.isRequiredFor(installedBuild) ?? false;

  /// Toon het updatescherm in plaats van de app?
  bool get showUpdate => available != null && (isRequired || !isPostponed);

  /// Loopt de download? (Tijdens het installatiescherm van Android niet:
  /// wie dat wegtikt, moet opnieuw kunnen proberen.)
  bool get isBusy => step == InstallStep.downloading;

  /// Kijkt of er een nieuwere versie is. Zonder [force] hoogstens om de
  /// [UpdateConfig.checkInterval].
  Future<void> check({bool force = false}) async {
    if (installedBuild <= 0 || isBusy) return;
    final DateTime now = _clock();
    final DateTime? last = _lastCheck;
    if (!force &&
        last != null &&
        now.difference(last) < UpdateConfig.checkInterval) {
      return;
    }
    _lastCheck = now;
    final AppVersion? latest = await _service.fetchLatest();
    if (latest == null || !latest.isNewerThan(installedBuild)) return;
    if (latest.build != available?.build) isPostponed = false;
    available = latest;
    _notify();
  }

  /// Downloadt en installeert de nieuwe versie.
  void update() {
    final AppVersion? version = available;
    if (version == null || isBusy) return;
    step = InstallStep.downloading;
    percent = 0;
    problem = null;
    _notify();
    unawaited(_install?.cancel());
    _install = _service
        .install(version)
        .listen(
          (progress) {
            step = progress.step;
            percent = progress.percent ?? percent;
            problem = progress.problem;
            _notify();
          },
          onError: (Object _) {
            step = InstallStep.failed;
            problem = InstallProblem.download;
            _notify();
          },
          onDone: () {
            // Stopt de stroom tijdens het downloaden, dan liep er iets mis.
            if (step == InstallStep.downloading) {
              step = InstallStep.failed;
              problem = InstallProblem.download;
              _notify();
            }
          },
        );
  }

  /// "Later": de app gaat verder; enkel bij een gewone update.
  void postpone() {
    if (isRequired) return;
    isPostponed = true;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_install?.cancel());
    super.dispose();
  }
}
