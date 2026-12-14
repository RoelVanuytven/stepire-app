import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/services/token_storage.dart';

/// Bewaart het token versleuteld op het toestel (Android Keystore) met
/// `flutter_secure_storage`. Gewone opslag zoals SharedPreferences is
/// leesbaar voor wie het toestel in handen heeft en dus niet geschikt.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'stepire_token';
  static const String _playerKey = 'stepire_player';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() {
    return _storage.read(key: _tokenKey);
  }

  @override
  Future<Player?> readPlayer() async {
    final String? raw = await _storage.read(key: _playerKey);
    if (raw == null) return null;
    try {
      return Player.fromJson(json.decode(raw) as Map<String, dynamic>);
    } on Object {
      // Onleesbare of verouderde gegevens: we doen alsof er niets bewaard is.
      return null;
    }
  }

  @override
  Future<void> save({required String token, required Player player}) async {
    await _storage.write(key: _tokenKey, value: token);
    await savePlayer(player);
  }

  @override
  Future<void> savePlayer(Player player) {
    return _storage.write(key: _playerKey, value: json.encode(player.toJson()));
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _playerKey);
  }
}
