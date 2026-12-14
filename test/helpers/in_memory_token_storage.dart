import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/services/token_storage.dart';

/// Opslag in het geheugen voor tests: zelfde afspraak als de echte opslag,
/// maar zonder het toestel nodig te hebben.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage({this.token, this.player});

  String? token;
  Player? player;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<Player?> readPlayer() async => player;

  @override
  Future<void> save({required String token, required Player player}) async {
    this.token = token;
    this.player = player;
  }

  @override
  Future<void> savePlayer(Player player) async {
    this.player = player;
  }

  @override
  Future<void> clear() async {
    token = null;
    player = null;
  }
}
