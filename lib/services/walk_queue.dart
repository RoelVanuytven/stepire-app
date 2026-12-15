import 'package:stepire_app/models/queued_walk.dart';
import 'package:stepire_app/services/local_file_store.dart';

/// De wachtrij op de gsm: wandelingen die zonder netwerk bewaard werden.
/// Blijft bewaard als de app sluit.
class WalkQueue {
  WalkQueue(this._files);

  static const String _file = 'walk-queue.json';

  final LocalFileStore _files;

  /// Alle wandelingen in de wachtrij, oudste eerst.
  Future<List<QueuedWalk>> all() async {
    final Object? data = await _files.readJson(_file);
    if (data is! List) return const [];
    return data
        .map((item) => QueuedWalk.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Zet een wandeling in de wachtrij.
  Future<void> add(QueuedWalk walk) async {
    final List<QueuedWalk> walks = [...await all(), walk];
    await _save(walks);
  }

  /// Haalt een verstuurde wandeling uit de wachtrij.
  Future<void> remove(String queueId) async {
    final List<QueuedWalk> walks = [
      for (final QueuedWalk walk in await all())
        if (walk.queueId != queueId) walk,
    ];
    await _save(walks);
  }

  Future<void> _save(List<QueuedWalk> walks) {
    return _files.writeJson(_file, walks.map((w) => w.toJson()).toList());
  }
}
