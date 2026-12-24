# API: welke endpoints de app gebruikt

De app praat enkel met de API-gateway van
[stepire-backend](https://github.com/RoelVanuytven/stepire-backend). Het volledige contract
(velden, foutcodes) staat daar in
[`openapi.yaml`](https://github.com/RoelVanuytven/stepire-backend/blob/main/openapi.yaml).

- **Serveradres**: enkel in `lib/config/api_config.dart` (`--dart-define=API_BASE_URL=...`).
- **Elk verzoek** gaat via `ApiClient` (`lib/services/api_client.dart`): token mee als
  `Authorization: Bearer <token>`, JSON in en uit, fouten als `ApiException` met een melding voor
  de speler. Een 401 logt uit; bij een andere fout (ook 429, te veel verzoeken) toont het scherm de melding uit de vaste foutvorm `{status, code, message}` van de backend.
- **Geen API-aanroepen in pages of widgets**: enkel in de serviceklassen hieronder.

| Serviceklasse         | Methode | Endpoint                                    | Gebruikt in                                                                                                                   |
| --------------------- | ------- | ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `StatusService`       | GET     | `/auth/status`                              | Profiel (verbindingstest)                                                                                                     |
| `AuthService`         | POST    | `/auth/register`                            | Registreren                                                                                                                   |
|                       | POST    | `/auth/login`                               | Inloggen                                                                                                                      |
|                       | GET     | `/players/me`                               | Profiel (ook bij het openen van het tabblad en na een wandeling)                                                              |
|                       | PUT     | `/players/me`                               | Profiel aanpassen                                                                                                             |
|                       | DELETE  | `/players/me`                               | Profiel → Account verwijderen                                                                                                 |
| `MapService`          | GET     | `/map/municipalities`                       | Kaart (zoeker), Rankings, Profiel (rijk per gemeente, offline). Sinds 0.17.0 heel België: `loaded`, `bounds`                  |
|                       | GET     | `/map/streets?bbox=`                        | Kaart (per vak van ±1 km, in ringen). Header `X-Map-Complete: false` = buurt wordt nog ingeladen → melding, vak later opnieuw |
|                       | GET     | `/map/loops?lat=&lon=&km=` of `&minPoints=` | Kaart → Plan een lus (afstand of punten)                                                                                      |
|                       | GET     | `/map/municipalities/{id}/streets`          | Profiel → Offline (Download mijn gemeente)                                                                                    |
| `StoryService`        | GET     | `/map/streets/{id}/story`                   | Kaart → straat → Straatverhaal                                                                                                |
|                       | POST    | `/map/streets/{id}/story-suggestions`       | Straatverhaal → Stel het voor                                                                                                 |
| `WalkService`         | POST    | `/walks`                                    | Opnemen → Stoppen (server niet bereikbaar: wachtrij)                                                                          |
|                       | GET     | `/walks?q=&sort=`                           | Wandelingen (zoeken, sorteren)                                                                                                |
|                       | GET     | `/walks/{id}`                               | Wandeling (detail met spoor)                                                                                                  |
|                       | PUT     | `/walks/{id}`                               | Wandeling aanpassen                                                                                                           |
|                       | DELETE  | `/walks/{id}`                               | Wandeling → Verwijderen (met bevestiging)                                                                                     |
| `RankingService`      | GET     | `/rankings/{level}/{areaId}?type=&q=`       | Rankings, straat op de kaart                                                                                                  |
| `WeatherService`      | GET     | `/weather/bonus?lat=&lon=`                  | Kaart en Opnemen (weer van nu)                                                                                                |
| `NotificationService` | GET     | `/notifications`                            | Meldingen                                                                                                                     |
|                       | POST    | `/notifications/read`                       | Meldingen (alles gelezen)                                                                                                     |
| `PushService`         | POST    | `/notifications/devices`                    | Na het inloggen (gsm aanmelden voor push)                                                                                     |
|                       | DELETE  | `/notifications/devices/{token}`            | Vlak voor het uitloggen                                                                                                       |
| `TreasureService`     | GET     | `/treasure?lat=&lon=`                       | Kaart (schatkist van vandaag)                                                                                                 |
| `GroupService`        | GET     | `/groups?q=&mine=`                          | Groepen (zoeken, mijn groepen)                                                                                                |
|                       | POST    | `/groups`                                   | Groep maken                                                                                                                   |
|                       | GET     | `/groups/{id}`                              | Groep                                                                                                                         |
|                       | PUT     | `/groups/{id}`                              | Groep aanpassen (eigenaar)                                                                                                    |
|                       | DELETE  | `/groups/{id}`                              | Groep → Verwijderen (met bevestiging)                                                                                         |
|                       | POST    | `/groups/{id}/join`                         | Groep → Aansluiten                                                                                                            |
|                       | DELETE  | `/groups/{id}/members/me`                   | Groep → Verlaten                                                                                                              |
| `GroupWalkService`    | POST    | `/groups/{id}/walks`                        | Groep → Start groepswandeling (QR-code)                                                                                       |
|                       | POST    | `/group-walks/join`                         | Ik wandel mee (code of QR)                                                                                                    |
|                       | GET     | `/group-walks/{id}`                         | Groepswandeling (wie is aanwezig)                                                                                             |
|                       | POST    | `/group-walks/{id}/ping`                    | Tijdens het opnemen, om de minuut                                                                                             |
|                       | POST    | `/group-walks/{id}/end`                     | Groepswandeling afsluiten                                                                                                     |
|                       | GET     | `/groups/rankings?type=`                    | Rankings → Verenigingen                                                                                                       |
| `GameService`         | GET     | `/badges`                                   | Profiel → Badges                                                                                                              |
|                       | GET     | `/weather/radar`                            | Kaart → Radar                                                                                                                 |
|                       | POST    | `/players/report`                           | Rankings → lang drukken op een speler (naam melden)                                                                           |

Samen alle 40 endpoints van de gateway. In tests vervangt `FakeBackend`
(`test/helpers/test_app.dart`) de server: geen netwerk nodig.
