import 'package:ota_update/ota_update.dart';
import 'package:stepire_app/models/install_progress.dart';
import 'package:stepire_app/services/apk_install_service.dart';

/// Bijwerken met het pakket `ota_update`: downloadt de APK in de eigen map van
/// de app en opent daarna het installatiescherm van Android. De eerste keer
/// vraagt Android of Stepire apps mag installeren.
class OtaApkInstallService implements ApkInstallService {
  @override
  Stream<InstallProgress> install(String url, {String? sha256}) {
    return OtaUpdate()
        .execute(
          url,
          destinationFilename: 'stepire-update.apk',
          sha256checksum: sha256,
        )
        .map(_toProgress);
  }

  static InstallProgress _toProgress(OtaEvent event) {
    return switch (event.status) {
      OtaStatus.DOWNLOADING => InstallProgress(
        InstallStep.downloading,
        percent: int.tryParse(event.value ?? ''),
      ),
      OtaStatus.INSTALLING ||
      OtaStatus.INSTALLATION_DONE ||
      OtaStatus.ALREADY_RUNNING_ERROR => const InstallProgress(
        InstallStep.installing,
      ),
      OtaStatus.PERMISSION_NOT_GRANTED_ERROR => const InstallProgress(
        InstallStep.failed,
        problem: InstallProblem.permission,
      ),
      OtaStatus.CHECKSUM_ERROR => const InstallProgress(
        InstallStep.failed,
        problem: InstallProblem.checksum,
      ),
      OtaStatus.INSTALLATION_ERROR => const InstallProgress(
        InstallStep.failed,
        problem: InstallProblem.install,
      ),
      _ => const InstallProgress(
        InstallStep.failed,
        problem: InstallProblem.download,
      ),
    };
  }
}
