import 'package:stepire_app/models/auth_session.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/services/api_client.dart';

/// Alle aanroepen rond het account: registreren, inloggen en het eigen
/// profiel (ophalen, aanpassen, verwijderen).
class AuthService {
  AuthService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Maakt een account aan. [parentEmail] is verplicht als de speler jonger
  /// is dan 13.
  Future<AuthSession> register({
    required String playerName,
    required String email,
    required String password,
    required bool isThirteenOrOlder,
    String? parentEmail,
  }) async {
    final Map<String, dynamic> body = await _apiClient
        .postJson('/auth/register', {
          'playerName': playerName,
          'email': email,
          'password': password,
          'isThirteenOrOlder': isThirteenOrOlder,
          if (!isThirteenOrOlder) 'parentEmail': parentEmail,
        });
    return AuthSession.fromJson(body);
  }

  /// Logt in met e-mailadres en wachtwoord.
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> body = await _apiClient.postJson('/auth/login', {
      'email': email,
      'password': password,
    });
    return AuthSession.fromJson(body);
  }

  /// Haalt het profiel van de ingelogde speler op.
  Future<Player> fetchMe() async {
    final Map<String, dynamic> body = await _apiClient.getJson('/players/me');
    return Player.fromJson(body);
  }

  /// Past spelersnaam en/of kleur aan; wat `null` is, blijft ongewijzigd.
  Future<Player> updateMe({String? playerName, String? color}) async {
    final Map<String, dynamic> body = await _apiClient.putJson('/players/me', {
      'playerName': ?playerName,
      'color': ?color,
    });
    return Player.fromJson(body);
  }

  /// Verwijdert het eigen account definitief.
  Future<void> deleteMe() {
    return _apiClient.delete('/players/me');
  }
}
