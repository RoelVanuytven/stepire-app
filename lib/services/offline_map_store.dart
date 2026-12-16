import 'package:stepire_app/models/geo_bounds.dart';
import 'package:stepire_app/models/offline_municipality.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/local_file_store.dart';

/// De offline kaart op de gsm: de gemeenten (laatst gekend) en de straten
/// van gedownloade gemeenten. De kaart valt hierop terug zonder netwerk.
class OfflineMapStore {
  OfflineMapStore(this._files);

  static const String _indexFile = 'offline-index.json';
  static const String _municipalitiesFile = 'municipalities.json';
  static const String _municipalitiesEtagFile = 'municipalities-etag.json';

  final LocalFileStore _files;
  List<Street>? _streets;

  /// De gedownloade gemeenten.
  Future<List<OfflineMunicipality>> downloaded() async {
    final Object? data = await _files.readJson(_indexFile);
    if (data is! List) return const [];
    return data
        .map(
          (item) => OfflineMunicipality.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  /// Bewaart alle straten van een gemeente (zoals de server ze stuurt).
  Future<OfflineMunicipality> saveMunicipality({
    required String municipalityId,
    required String name,
    required List<dynamic> streetsJson,
    DateTime? now,
  }) async {
    await _files.writeJson(_streetsFile(municipalityId), streetsJson);
    final OfflineMunicipality saved = OfflineMunicipality(
      municipalityId: municipalityId,
      name: name,
      streetCount: streetsJson.length,
      savedAt: now ?? DateTime.now(),
    );
    final List<OfflineMunicipality> index = [
      for (final OfflineMunicipality item in await downloaded())
        if (item.municipalityId != municipalityId) item,
      saved,
    ];
    await _files.writeJson(
      _indexFile,
      index.map((item) => item.toJson()).toList(),
    );
    _streets = null;
    return saved;
  }

  /// Wist een gedownloade gemeente.
  Future<void> removeMunicipality(String municipalityId) async {
    await _files.delete(_streetsFile(municipalityId));
    final List<OfflineMunicipality> index = await downloaded();
    await _files.writeJson(_indexFile, [
      for (final OfflineMunicipality item in index)
        if (item.municipalityId != municipalityId) item.toJson(),
    ]);
    _streets = null;
  }

  /// Onthoudt de lijst gemeenten (zoals de server ze stuurt) en haar
  /// [etag] (sinds 0.18.0), om later enkel te vragen of er iets veranderde.
  Future<void> saveMunicipalities(
    List<dynamic> municipalitiesJson, {
    String? etag,
  }) async {
    await _files.writeJson(_municipalitiesFile, municipalitiesJson);
    if (etag == null) {
      await _files.delete(_municipalitiesEtagFile);
    } else {
      await _files.writeJson(_municipalitiesEtagFile, etag);
    }
  }

  /// De ETag van de bewaarde lijst gemeenten, of null.
  Future<String?> municipalitiesEtag() async {
    final Object? data = await _files.readJson(_municipalitiesEtagFile);
    return data is String ? data : null;
  }

  /// De laatst gekende lijst gemeenten (JSON), of leeg.
  Future<List<dynamic>> municipalities() async {
    final Object? data = await _files.readJson(_municipalitiesFile);
    return data is List ? data : const [];
  }

  /// De bewaarde straten die [bounds] raken.
  Future<List<Street>> streetsIn(GeoBounds bounds) async {
    final List<Street> all = _streets ??= await _loadAll();
    return all.where((street) => _touches(street, bounds)).toList();
  }

  Future<List<Street>> _loadAll() async {
    final List<Street> streets = [];
    for (final OfflineMunicipality item in await downloaded()) {
      final Object? data = await _files.readJson(
        _streetsFile(item.municipalityId),
      );
      if (data is! List) continue;
      streets.addAll(
        data.map((json) => Street.fromJson(json as Map<String, dynamic>)),
      );
    }
    return streets;
  }

  static bool _touches(Street street, GeoBounds bounds) {
    for (final line in street.lines) {
      for (final point in line) {
        if (point.latitude >= bounds.minLat &&
            point.latitude <= bounds.maxLat &&
            point.longitude >= bounds.minLon &&
            point.longitude <= bounds.maxLon) {
          return true;
        }
      }
    }
    return false;
  }

  static String _streetsFile(String municipalityId) =>
      'streets-$municipalityId.json';
}
