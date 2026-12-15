import 'package:stepire_app/models/install_progress.dart';

/// Downloadt een APK en opent het installatiescherm van Android. De echte
/// versie is `OtaApkInstallService`; tests gebruiken een nep-versie.
abstract class ApkInstallService {
  /// Downloadt [url] (nagekeken met [sha256] als die er is) en start de
  /// installatie. De stroom meldt de voortgang.
  Stream<InstallProgress> install(String url, {String? sha256});
}
