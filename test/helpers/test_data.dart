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

/// Twee gemeenten zoals `GET /map/municipalities` ze stuurt.
const String testMunicipalitiesJson =
    '[{"municipalityId":"balen","name":"Balen","center":[5.17,51.17],'
    '"districts":[{"districtId":"balen-balen","name":"Balen"},'
    '{"districtId":"balen-olmen","name":"Olmen"}]},'
    '{"municipalityId":"mol","name":"Mol","center":[5.11,51.19],'
    '"districts":[{"districtId":"mol-mol","name":"Mol"}]}]';

/// Twee straten zoals `GET /map/streets` ze stuurt: een vrije straat in twee
/// stukken en een straat met een eigenaar.
const String testStreetsJson =
    '[{"streetId":"balen-olmen-kerkstraat","name":"Kerkstraat",'
    '"districtId":"balen-olmen","lengthMeters":340,'
    '"lines":[[[5.170,51.170],[5.171,51.171]],[[5.171,51.171],[5.173,51.171]]],'
    '"ownerName":null,"ownerColor":null},'
    '{"streetId":"balen-olmen-molenweg","name":"Molenweg",'
    '"districtId":"balen-olmen","lengthMeters":120,'
    '"lines":[[[5.172,51.172],[5.174,51.172]]],'
    '"ownerName":"StapGraaf42","ownerColor":"#C4552D"}]';
