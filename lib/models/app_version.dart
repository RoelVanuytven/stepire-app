/// De nieuwste test-APK, zoals de CI die beschrijft in `version.json` naast de
/// APK op de releasepagina `test-apk`.
class AppVersion {
  const AppVersion({
    required this.build,
    required this.minBuild,
    required this.name,
    required this.apkUrl,
    this.sha256,
  });

  /// Leest `version.json`.
  factory AppVersion.fromJson(Map<String, dynamic> json) {
    final int build = (json['build'] as num).toInt();
    return AppVersion(
      build: build,
      minBuild: (json['minBuild'] as num?)?.toInt() ?? build,
      name: json['name'] as String? ?? '$build',
      apkUrl: json['apkUrl'] as String,
      sha256: json['sha256'] as String?,
    );
  }

  /// Buildnummer van de nieuwste APK.
  final int build;

  /// Oudere builds dan dit moeten bijwerken (geen "Later").
  final int minBuild;

  /// Versie voor mensen, bv. `1.0.0+57`.
  final String name;

  /// Waar de APK staat.
  final String apkUrl;

  /// SHA-256 van de APK; de download wordt ermee nagekeken.
  final String? sha256;

  /// Is deze versie nieuwer dan [installedBuild]?
  bool isNewerThan(int installedBuild) => build > installedBuild;

  /// Moet [installedBuild] verplicht bijwerken?
  bool isRequiredFor(int installedBuild) => installedBuild < minBuild;
}
