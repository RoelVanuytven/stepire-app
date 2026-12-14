import 'package:stepire_app/models/player.dart';

/// Vaste voorbeeldgegevens voor de tests.
const Player testPlayer = Player(
  playerId: '11111111-2222-3333-4444-555555555555',
  playerName: 'StapGraaf42',
  email: 'stap@example.com',
  color: '#C4552D',
  empireMeters: 12400,
  points: 3210,
);

/// Het profiel zoals de backend het als JSON stuurt.
const String testPlayerJson =
    '{"playerId":"11111111-2222-3333-4444-555555555555",'
    '"playerName":"StapGraaf42","email":"stap@example.com",'
    '"color":"#C4552D","empireMeters":12400,"points":3210}';

/// Het antwoord van de backend na registreren of inloggen.
const String testSessionJson = '{"token":"het-token","player":$testPlayerJson}';
