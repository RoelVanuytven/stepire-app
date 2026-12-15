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
    '{"municipalityId":"mol","empireMeters":5600}],'
    '"shield":{"active":false,"activeStreakDays":4,"daysToShield":3}}';

/// Het antwoord van de backend na registreren of inloggen.
const String testSessionJson = '{"token":"het-token","player":$testPlayerJson}';

/// Twee gemeenten zoals `GET /map/municipalities` ze stuurt.
const String testMunicipalitiesJson =
    '[{"municipalityId":"balen","name":"Balen","center":[5.17,51.17],'
    '"provinceId":"antwerpen",'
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

/// Twee meldingen zoals `GET /notifications` ze stuurt: één ongelezen.
const String testNotificationsJson =
    '{"unreadCount":1,"items":[{"notificationId":2,"type":"STREET_LOST",'
    '"text":"Fien heeft de Kerkstraat veroverd. Pak ze terug!",'
    '"streetId":"balen-olmen-kerkstraat","streetName":"Kerkstraat",'
    '"otherPlayerName":"Fien","points":null,'
    '"createdAt":"2026-12-15T08:00:00Z","read":false},'
    '{"notificationId":1,"type":"TREASURE_FOUND",'
    '"text":"Schatkist gevonden in de Molenweg: +50 punten!",'
    '"streetId":"balen-olmen-molenweg","streetName":"Molenweg",'
    '"otherPlayerName":null,"points":50,'
    '"createdAt":"2026-12-14T17:30:00Z","read":true}]}';

/// De schatkist van vandaag zoals `GET /treasure` ze stuurt.
const String testTreasureJson =
    '{"streetId":"balen-olmen-molenweg","streetName":"Molenweg",'
    '"position":[5.173,51.172],"expiresAt":"2099-12-31T23:00:00Z",'
    '"found":false,"points":50}';

/// Een lopende groepswandeling met twee deelnemers, één al aanwezig.
const String testGroupWalkJson =
    '{"groupWalkId":"gw-1","groupId":"g-1","groupName":"Wandelclub De Wezelaars",'
    '"code":"K7Q2MX","joinLink":"stepire://groepswandeling/K7Q2MX",'
    '"startedAt":"2026-12-15T09:00:00Z","endedAt":null,"isHost":true,'
    '"participants":[{"playerName":"StapGraaf42","color":"#C4552D","present":true},'
    '{"playerName":"Fien","color":"#D9A441","present":false}]}';

/// De ranking van de verenigingen.
const String testClubRankingJson =
    '[{"rank":1,"groupId":"g-1","name":"Wandelclub De Wezelaars",'
    '"memberCount":12,"activeMembers":7,"monthScore":340,"empireMeters":18400,'
    '"isMine":true},{"rank":2,"groupId":"g-2","name":"Joggers van Balen",'
    '"memberCount":5,"activeMembers":2,"monthScore":120,"empireMeters":2400,'
    '"isMine":false}]';

/// Twee lussen van de lusplanner.
const String testLoopsJson =
    '[{"loopId":1,"lengthMeters":4120,"expectedPoints":640,"newStreets":9,'
    '"conquerableStreets":14,"streetNames":["Kerkstraat","Molenweg"],'
    '"line":[[5.170,51.170],[5.173,51.171],[5.172,51.173],[5.170,51.170]]},'
    '{"loopId":2,"lengthMeters":3800,"expectedPoints":410,"newStreets":3,'
    '"conquerableStreets":8,"streetNames":["Dorpsstraat"],'
    '"line":[[5.170,51.170],[5.168,51.172],[5.170,51.170]]}]';

/// Twee badges: één behaald, één niet.
const String testBadgesJson =
    '[{"badgeId":"ONTDEKKER","name":"Ontdekker",'
    '"description":"Wandel in 25 verschillende straten","earned":true,'
    '"progress":25,"target":25},{"badgeId":"REGENRIDDER","name":"Regenridder",'
    '"description":"Wandel 3 keer in de regen","earned":false,'
    '"progress":1,"target":3}]';

/// Het nieuwste radarbeeld.
const String testRadarJson =
    '{"tileUrl":"https://r.example/v2/b/256/{z}/{x}/{y}/2/1_0.png",'
    '"time":"2026-12-15T09:00:00Z","attribution":"Radar: LibreWXR (CC-BY-4.0)"}';

/// Een geopend straatverhaal (`GET /map/streets/{id}/story`), jarig vandaag.
const String testStoryUnlockedJson =
    '{"streetId":"balen-olmen-kerkstraat","streetName":"Kerkstraat",'
    '"status":"UNLOCKED","title":"Pieter Coutereel",'
    '"description":"Vlaams dichter","text":"Pieter Coutereel was een dichter.",'
    '"wikipediaUrl":"https://nl.wikipedia.org/wiki/Pieter_Coutereel",'
    '"source":"OPENSTREETMAP",'
    '"dates":[{"kind":"GEBOORTE","month":12,"day":15,"year":1826,'
    '"label":"geboren op 15 december 1826"}],'
    '"birthday":{"title":"Pieter Coutereel","kind":"GEBOORTE","years":200,'
    '"multiplier":5},'
    '"suggestUrl":"https://mapcomplete.org/etymology?z=18&lat=51.17&lon=5.17"}';

/// Een verhaal dat nog op slot zit.
const String testStoryLockedJson =
    '{"streetId":"balen-olmen-kerkstraat","streetName":"Kerkstraat",'
    '"status":"LOCKED","title":"Pieter Coutereel","source":"OPENSTREETMAP",'
    '"dates":[],"birthday":null,'
    '"suggestUrl":"https://mapcomplete.org/etymology?z=18&lat=51.17&lon=5.17"}';

/// Een straat zonder verhaal.
const String testStoryNoneJson =
    '{"streetId":"balen-olmen-kerkstraat","streetName":"Kerkstraat",'
    '"status":"NONE","dates":[],'
    '"suggestUrl":"https://mapcomplete.org/etymology?z=18&lat=51.17&lon=5.17"}';
