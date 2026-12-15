import 'package:stepire_app/services/local_file_store.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/services/walk_queue.dart';

/// De offline kaart en de wachtrij van de app, gemaakt van de gedeelde
/// [LocalFileStore]. Zonder gedeelde opslag (in tests) zijn beide null en
/// werkt de app zoals vroeger: enkel online.
class OfflineServices {
  OfflineServices._();

  static OfflineMapStore? _map;
  static WalkQueue? _queue;
  static LocalFileStore? _from;

  /// De offline kaart, of null.
  static OfflineMapStore? get map {
    _refresh();
    return _map;
  }

  /// De wachtrij, of null.
  static WalkQueue? get queue {
    _refresh();
    return _queue;
  }

  static void _refresh() {
    final LocalFileStore? store = LocalFileStore.shared;
    if (identical(store, _from)) return;
    _from = store;
    _map = store == null ? null : OfflineMapStore(store);
    _queue = store == null ? null : WalkQueue(store);
  }
}
