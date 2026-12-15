import 'package:stepire_app/models/municipality_empire.dart';
import 'package:stepire_app/models/player.dart';

/// Vaste voorbeeldgegevens voor de tests.
const Player testPlayer = Player(
  playerId: '11111111-2222-3333-4444-555555555555',
  playerName: 'StapGraaf42',
  email: 'stap@example.com',
  color: '#C4552D',
  empireMeters: 12400,
  points: 3210,
  empireByMunicipality: [
    MunicipalityEmpire(municipalityId: 'balen', empireMeters: 6800),
    MunicipalityEmpire(municipalityId: 'mol', empireMeters: 5600),
  ],
);

/// Het profiel zoals de backend het als JSON stuurt.
const String testPlayerJson =
    '{"playerId":"11111111-2222-3333-4444-555555555555",'
    '"playerName":"StapGraaf42","email":"stap@example.com",'
    '"color":"#C4552D","empireMeters":12400,"points":3210,'
    '"empireByMunicipality":[{"municipalityId":"balen","empireMeters":6800},'
    '{"municipalityId":"mol","empireMeters":5600}]}';

/// Het antwoord van de backend na registreren of inloggen.
const String testSessionJson = '{"token":"het-token","player":$testPlayerJson}';

/// Twee gemeenten zoals `GET /map/municipalities` ze stuurt.
const String testMunicipalitiesJson =
    '[{"municipalityId":"balen","name":"Balen","center":[5.17,51.17],'
    '"totalLengthMeters":200000,'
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

/// Een berekende wandeling zoals `POST /walks` of `GET /walks/{id}` ze stuurt.
const String testWalkJson =
    '{"walkId":"w1","name":"Avondwandeling","note":"Mooi weer",'
    '"startedAt":"2026-12-14T17:00:00Z","endedAt":"2026-12-14T17:42:00Z",'
    '"status":"SCORED","distanceMeters":2300,"points":184,"weatherBonus":"NONE",'
    '"streets":[{"streetId":"balen-olmen-kerkstraat","name":"Kerkstraat",'
    '"points":50,"conquered":true,"coveragePercent":100},'
    '{"streetId":"balen-olmen-molenweg",'
    '"name":"Molenweg","points":34,"conquered":false,"coveragePercent":35}],'
    '"breakdown":{"basePoints":80,"fullStreetPoints":12,"discoveryPoints":92,'
    '"weatherPoints":0},'
    '"track":[[5.170,51.170],[5.171,51.171],[5.172,51.171]]}';

/// Een wandeling waarvan de punten nog berekend worden.
const String testPendingWalkJson =
    '{"walkId":"w2","name":"Wandeling van 15 december",'
    '"startedAt":"2026-12-15T09:00:00Z","endedAt":"2026-12-15T09:30:00Z",'
    '"status":"PENDING","distanceMeters":1800,"points":0,"weatherBonus":"NONE",'
    '"streets":[]}';

/// De lijst met wandelingen (zonder spoor).
const String testWalksJson = '[$testWalkJson,$testPendingWalkJson]';

/// Een ranking zoals `GET /rankings/{level}/{areaId}` ze stuurt: de Baron en
/// de ingelogde speler.
const String testRankingJson =
    '[{"rank":1,"playerName":"StapGraaf42","color":"#C4552D",'
    '"empireMeters":12400,"points":3210,"title":"Baron","isMe":false},'
    '{"rank":2,"playerName":"Wandelaar","color":"#8A6A88",'
    '"empireMeters":340,"points":120,"title":null,"isMe":true}]';

/// Een groep in de lijst (zonder leden), zoals `GET /groups` ze stuurt.
const String testGroupListItemJson =
    '{"groupId":"g1","name":"Chiro zondag","description":"Elke zondag",'
    '"ownerName":"StapGraaf42","memberCount":12,"isMember":false,'
    '"isOwner":false,"createdAt":"2026-12-15T08:00:00Z"}';

/// De groepenlijst.
const String testGroupsJson = '[$testGroupListItemJson]';

/// Eén groep met haar leden, zoals `GET /groups/{groupId}` ze stuurt.
const String testGroupJson =
    '{"groupId":"g1","name":"Chiro zondag","description":"Elke zondag",'
    '"ownerName":"StapGraaf42","memberCount":2,"isMember":false,'
    '"isOwner":false,"createdAt":"2026-12-15T08:00:00Z","members":['
    '{"playerName":"StapGraaf42","color":"#C4552D","isOwner":true},'
    '{"playerName":"Wandelaar","color":"#8A6A88","isOwner":false}]}';

/// Dezelfde groep, nu met de ingelogde speler als eigenaar.
const String testOwnGroupJson =
    '{"groupId":"g2","name":"Mijn ploeg","description":null,'
    '"ownerName":"Wandelaar","memberCount":1,"isMember":true,'
    '"isOwner":true,"createdAt":"2026-12-15T08:00:00Z","members":['
    '{"playerName":"Wandelaar","color":"#8A6A88","isOwner":true}]}';
