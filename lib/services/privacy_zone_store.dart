import 'package:stepire_app/models/privacy_zone.dart';
import 'package:stepire_app/services/local_file_store.dart';

/// Je privacyzone, enkel op de gsm bewaard (nooit op de server).
class PrivacyZoneStore {
  PrivacyZoneStore(this._files);

  static const String _file = 'privacy-zone.json';

  final LocalFileStore _files;

  /// De zone, of null als je er geen instelde.
  Future<PrivacyZone?> load() async {
    final Object? data = await _files.readJson(_file);
    return data is Map<String, dynamic> ? PrivacyZone.fromJson(data) : null;
  }

  /// Bewaart de zone.
  Future<void> save(PrivacyZone zone) => _files.writeJson(_file, zone.toJson());

  /// Wist de zone.
  Future<void> clear() => _files.delete(_file);
}
