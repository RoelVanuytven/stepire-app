import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:stepire_app/config/update_config.dart';
import 'package:stepire_app/models/app_version.dart';
import 'package:stepire_app/models/install_progress.dart';
import 'package:stepire_app/services/apk_install_service.dart';
import 'package:stepire_app/services/ota_apk_install_service.dart';

/// Updates van de test-APK: kijkt in `version.json` op GitHub welke build de
/// nieuwste is en installeert die. Dit is geen API van onze backend, dus niet
/// via `ApiClient`.
class AppUpdateService {
  AppUpdateService({
    http.Client? httpClient,
    ApkInstallService? installer,
    this.versionUrl = UpdateConfig.versionUrl,
  }) : _http = httpClient ?? http.Client(),
       _installer = installer ?? OtaApkInstallService();

  final http.Client _http;
  final ApkInstallService _installer;

  /// Adres van `version.json`.
  final String versionUrl;

  /// De nieuwste versie, of null als dat niet te achterhalen is (geen
  /// netwerk, nog geen `version.json`, onleesbaar). Een fout blokkeert de app
  /// nooit.
  Future<AppVersion?> fetchLatest() async {
    try {
      final http.Response response = await _http
          .get(Uri.parse(versionUrl))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final Object? body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is! Map<String, dynamic>) return null;
      return AppVersion.fromJson(body);
    } on Object {
      return null;
    }
  }

  /// Downloadt en installeert [version].
  Stream<InstallProgress> install(AppVersion version) =>
      _installer.install(version.apkUrl, sha256: version.sha256);
}
