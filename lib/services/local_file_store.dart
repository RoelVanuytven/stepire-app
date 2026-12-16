import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Bewaart JSON-bestanden in een eigen map van de app op de gsm (offline
/// kaart en wachtrij). Eén gedeelde instantie ([shared]) wordt in `main()`
/// aangemaakt; in tests blijft die leeg en staat offline uit, of geeft een
/// test een tijdelijke map mee.
class LocalFileStore {
  LocalFileStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _appDirectory;

  /// De gedeelde opslag van de app, of null (offline uit).
  static LocalFileStore? shared;

  final Future<Directory> Function() _directory;
  Directory? _resolved;

  static Future<Directory> _appDirectory() async {
    final Directory documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}${Platform.pathSeparator}stepire');
  }

  Future<File> _file(String name) async {
    final Directory dir = _resolved ??= await _directory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}${Platform.pathSeparator}$name');
  }

  /// Leest [name], of null als het bestand niet bestaat of onleesbaar is.
  Future<Object?> readJson(String name) async {
    final File file = await _file(name);
    if (!await file.exists()) return null;
    try {
      return json.decode(await file.readAsString());
    } on FormatException {
      return null;
    }
  }

  /// Schrijft [data] als JSON naar [name] (eerst naar een tijdelijk bestand,
  /// zodat een half geschreven bestand nooit blijft staan).
  Future<void> writeJson(String name, Object? data) async {
    final File file = await _file(name);
    final File temp = File('${file.path}.tmp');
    await temp.writeAsString(json.encode(data), flush: true);
    await temp.rename(file.path);
  }

  /// De bestanden waarvan de naam met [prefix] begint, met het moment van
  /// de laatste wijziging (bv. om oude bewaarde vakken op te ruimen).
  Future<List<({String name, DateTime modified})>> list(String prefix) async {
    final Directory dir = _resolved ??= await _directory();
    if (!await dir.exists()) return const [];
    final List<({String name, DateTime modified})> found = [];
    await for (final FileSystemEntity entity in dir.list()) {
      if (entity is! File) continue;
      final String name = entity.uri.pathSegments.last;
      if (!name.startsWith(prefix) || name.endsWith('.tmp')) continue;
      found.add((name: name, modified: await entity.lastModified()));
    }
    return found;
  }

  /// Wist [name] (bestaat het niet, dan gebeurt er niets).
  Future<void> delete(String name) async {
    final File file = await _file(name);
    if (await file.exists()) await file.delete();
  }
}
