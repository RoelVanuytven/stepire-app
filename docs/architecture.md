# Architectuur van stepire-app

Kort overzicht voor wie (mens of AI-agent) iets wil aanpassen. De afspraken staan in
[AGENTS.md](../AGENTS.md), de bouwstenen in het [design system](design-system.md), de
endpoints in [api.md](api.md).

## Lagen

```mermaid
flowchart TD
  pages[pages: één scherm per bestand] --> widgets[widgets: herbruikbare onderdelen]
  pages --> vm[viewmodels: toestand, zoeken, filteren, sorteren]
  vm --> services[services: API-aanroepen via ApiClient, opslag, locatie]
  services --> models[models: fromJson / toJson]
  services --> gw[(API-gateway van stepire-backend)]
  config[config: serveradres, thema, kleuren, AppSpacing] -.-> pages & widgets
```

| Map | Wat erin hoort | Wat er niet in hoort |
|-----|----------------|----------------------|
| `config/` | `ApiConfig` (enige plaats van het serveradres), thema, kleuren, `AppSpacing`, `Validators`, `Formatters` | toestand |
| `models/` | onveranderlijke gegevens met `fromJson` / `toJson` | API-aanroepen |
| `services/` | `ApiClient` + één `...Service` per onderdeel van de backend; `TokenStorage`, `LocationService`, offline-opslag | widgets |
| `viewmodels/` | `ChangeNotifier`s: laden, fout, leeg, gevuld; zoeken (300 ms), filteren, sorteren | `BuildContext` |
| `pages/` | `Scaffold` + `AppBar`, zet widgets samen, navigeert | spellogica, API-aanroepen |
| `widgets/` | één taak per widget, kleuren uit het thema, afstanden uit `AppSpacing` | API-aanroepen |

Geen state management-pakket: `setState` per scherm en `ChangeNotifier` waar meerdere widgets
dezelfde toestand delen.

## Opbouw van de app

```text
StepireApp ── AuthScopeWidget (AuthViewModel voor alle schermen)
                └─ AuthGateWidget
                     ├─ onbekend  → laadscherm
                     ├─ uitgelogd → WelcomePage → RegisterPage / LoginPage
                     └─ ingelogd  → HomePage
                                     ├─ GameEventsScopeWidget (na een wandeling: kaart, lijst en profiel opnieuw laden)
                                     ├─ WalkQueueViewModel (wandelingen zonder netwerk later versturen)
                                     └─ IndexedStack + NavigationBar:
                                          Kaart · Wandelingen · Rankings · Groepen · Profiel
```

- **IndexedStack** houdt de vijf hoofdschermen in leven (geen herladen bij wisselen). Daarom
  laadt `HomePage` het profiel zelf opnieuw bij het openen van het tabblad Profiel en na een
  bewaarde wandeling.
- **Detail- en formulierschermen** (wandeling, groep, opnemen, resultaat, meldingen) worden met
  `Navigator.push` geopend en hebben een `AppBar` met terugknop.

## Belangrijke stromen

| Stroom | Klassen |
|--------|---------|
| Inloggen | `LoginPage` → `AuthViewModel.login` → `AuthService` → token in `SecureTokenStorage` → `AuthGateWidget` toont `HomePage` |
| Kaart | `MapPage` → `MapViewModel` → `LocationService` + `MapService` (vakken van ±1 km in ringen, offline uit `OfflineMapStore`; header `X-Map-Complete`: een onvolledig vak komt later opnieuw). Vakken via `StreetTilesViewModel` (ook bij een wandeling en het opnemen): eerst uit `StreetTileCacheService` (geheugen + gsm, 30 dagen), dan stil ververst met ETag/304 (sinds 0.18.0). Gemeente zoeken: `MunicipalitySearchViewModel` (heel België, zonder accenten), ook in Rankings en Offline |
| Opnemen | `RecordWalkPage` → `RecordWalkViewModel` → `LocationService.trackPoints()` (voorgrondservice; `SharedPositionSource` stopt eerst de gewone meting van de kaart, want geolocator kent er maar één tegelijk) → `WalkService.createWalk` → `WalkResultPage` |
| Zonder netwerk | `WalkService` zet de wandeling in `WalkQueue`; `WalkQueueViewModel` verstuurt ze later |
| Rankings | `RankingsPage` → `RankingsViewModel` (zoeken, niveau, sorteren) → `RankingService` |
| Groepen | `GroupsPage` / `GroupDetailPage` / `GroupFormPage` → `GroupsViewModel`, `GroupDetailViewModel` → `GroupService` |
| Groepswandeling | `GroupWalkPage` → `GroupWalkViewModel` + `GroupWalkPinger` (om de minuut) → `GroupWalkService` |

## Fouten en toestanden

- Elke fout van de backend wordt een `ApiException` met een melding voor de speler; schermen tonen
  ze in een `MessageWidget` of `SnackBar`.
- Een 401 (token verlopen of account weg) logt overal uit via `ApiClient.onUnauthorized`.
- Elke lijst kent vier toestanden: laden (`LoadingWidget`), fout (met *Opnieuw*), leeg (met
  uitleg), gevuld.

## Tests

| Soort | Waar |
|-------|------|
| Modellen | `test/models/` (JSON heen en terug) |
| Services | `test/services/` met `MockClient`, zonder netwerk |
| Viewmodels | `test/viewmodels/` (zoeken, sorteren, toestanden) |
| Schermen en widgets | `test/pages/`, `test/widgets/` met `FakeBackend` en `testApp` uit `test/helpers/` |

`make test` draait alles; de CI doet dat bij elke pull request.
