import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/auth_session.dart';
import 'package:stepire_app/models/player.dart';

import '../helpers/test_data.dart';

void main() {
  test('Player.fromJson leest alle velden', () {
    final Player player = Player.fromJson(
      json.decode(testPlayerJson) as Map<String, dynamic>,
    );

    expect(player.playerId, '11111111-2222-3333-4444-555555555555');
    expect(player.playerName, 'StapGraaf42');
    expect(player.email, 'stap@example.com');
    expect(player.color, '#C4552D');
    expect(player.empireMeters, 12400);
    expect(player.points, 3210);
  });

  test('Player.fromJson vult ontbrekende optionele velden met 0', () {
    final Player player = Player.fromJson(const {
      'playerId': 'abc',
      'playerName': 'Stap',
      'color': '#8A6A88',
    });

    expect(player.email, '');
    expect(player.empireMeters, 0);
    expect(player.points, 0);
  });

  test('toJson en fromJson zijn elkaars omgekeerde', () {
    final Player copy = Player.fromJson(testPlayer.toJson());

    expect(copy.playerId, testPlayer.playerId);
    expect(copy.playerName, testPlayer.playerName);
    expect(copy.color, testPlayer.color);
    expect(copy.points, testPlayer.points);
  });

  test('AuthSession.fromJson leest token en speler', () {
    final AuthSession session = AuthSession.fromJson(
      json.decode(testSessionJson) as Map<String, dynamic>,
    );

    expect(session.token, 'het-token');
    expect(session.player.playerName, 'StapGraaf42');
  });
}
