import 'package:stepire_app/models/player.dart';

/// Het antwoord na registreren of inloggen: het token en het profiel.
class AuthSession {
  const AuthSession({required this.token, required this.player});

  /// API -> app: maakt een [AuthSession] uit JSON.
  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: json['token'] as String,
      player: Player.fromJson(json['player'] as Map<String, dynamic>),
    );
  }

  /// JWT dat bij elk verzoek meegaat in de header `Authorization`.
  final String token;

  /// De ingelogde speler.
  final Player player;
}
