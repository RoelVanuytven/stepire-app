import 'package:stepire_app/models/player.dart';

/// Bewaart het token en het laatst gekende profiel op het toestel, zodat de
/// speler ingelogd blijft na het sluiten van de app.
///
/// Dit is enkel de afspraak (interface). De echte opslag staat in
/// `SecureTokenStorage`; tests gebruiken een versie in het geheugen.
abstract class TokenStorage {
  /// Het bewaarde token, of `null` als niemand ingelogd is.
  Future<String?> readToken();

  /// Het laatst bewaarde profiel, of `null`.
  Future<Player?> readPlayer();

  /// Bewaart token en profiel na registreren of inloggen.
  Future<void> save({required String token, required Player player});

  /// Werkt enkel het bewaarde profiel bij (na een wijziging).
  Future<void> savePlayer(Player player);

  /// Wist alles (uitloggen of account verwijderd).
  Future<void> clear();
}
