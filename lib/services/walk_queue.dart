import 'package:stepire_app/models/queued_walk.dart';
import 'package:stepire_app/services/local_file_store.dart';

/// De wachtrij op de gsm: wandelingen die zonder netwerk bewaard werden.
/// Blijft bewaard als de app sluit.
class WalkQueue {
  WalkQueue(this._files);

  static const String _file = 'walk-queue.json';

  final LocalFileStore _files;

  // Toevoegen en weghalen lezen eerst het bestand en schrijven het dan
  // opnieuw. Lopen er twee tegelijk, dan kan de ene het werk van de andere
  // overschrijven: daarom wachten ze op elkaar.
  Future<void> _busy = Future<void>.value();

  Future<void> _oneByOne(Future<void> Function() change) {
    final Future<void> next = _busy.then((_) => change());
    _busy = next.catchError((Object _) {});
    return next;
  }

  /// Alle wandelingen in de wachtrij, oudste eerst.
  Future<List<QueuedWalk>> all() async {
    final Object? data = await _files.readJson(_file);
    if (data is! List) return const [];
    final List<QueuedWalk> walks = [];
    for (final Object? item in data) {
      try {
        walks.add(QueuedWalk.fromJson(item! as Map<String, dynamic>));
      } on Object {
        // Eén onleesbare wandeling mag de andere niet tegenhouden.
      }
    }
    return walks;
  }

  /// Zet een wandeling in de wachtrij.
  Future<void> add(QueuedWalk walk) {
    return _oneByOne(() async {
      final List<QueuedWalk> walks = [
        for (final QueuedWalk queued in await all())
          if (queued.queueId != walk.queueId) queued,
        walk,
      ];
      await _save(walks);
    });
  }

  /// Haalt een verstuurde wandeling uit de wachtrij.
  Future<void> remove(String queueId) {
    return _oneByOne(() async {
      final List<QueuedWalk> walks = [
        for (final QueuedWalk walk in await all())
          if (walk.queueId != queueId) walk,
      ];
      await _save(walks);
    });
  }

  Future<void> _save(List<QueuedWalk> walks) {
    return _files.writeJson(_file, walks.map((w) => w.toJson()).toList());
  }
}
