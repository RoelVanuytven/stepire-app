# Meewerken aan stepire-app

## Werkwijze

1. Maak per taak een branch vanaf `main`: `feature/<korte-naam>` of `fix/<korte-naam>`.
2. Werk in kleine commits met een duidelijke boodschap (wat en waarom).
3. Controleer lokaal voor je pusht: `make format`, `make lint`, `make test`.
4. Open een pull request naar `main`. De CI moet groen zijn voor je merget.

## Branch protection

`main` is een beschermde branch (protected branch) volgens deze afspraak; een regel in de
GitHub-instellingen is (nog) niet nodig. Er wordt nooit rechtstreeks op `main` gepusht: elke
wijziging komt via een pull request en wordt pas gemerged als _Flutter analyze, test and build_
(`main-flow.yml`) en _Secrets scan_ / _Dependency scan_ (`security.yml`) groen zijn. Een review is
niet verplicht (team van twee); wie merget, kijkt de checks na. Squash-merge: één commit per
pull request op `main`.

## Code-afspraken

- `models`: Dart-klassen met `fromJson` / `toJson`.
- `services`: alle API-aanroepen, altijd via `ApiClient`. Fouten komen binnen als `ApiException`
  met een melding die je aan de gebruiker kan tonen.
- `pages`: één scherm per bestand, met een `Scaffold` en een `AppBar` met titel.
- `widgets`: herbruikbare onderdelen met één duidelijke taak.
- `viewmodels`: zoeken, filteren en sorteren.
- Geen API-aanroepen of spellogica in widgets. Geen bestanden boven ±250 regels.
- Documenteer elke klasse met een `///`-commentaar: wat doet ze en waarom.

## Tests

- Modellen en services krijgen unit tests (services met `MockClient`, zonder netwerk).
- Schermen krijgen widgettests voor de belangrijkste handelingen.
- Opbouw van een test: Arrange / Act / Assert.

## Testen op een toestel

- Emulator: start de backend lokaal en daarna `flutter run`.
- Echte gsm: `flutter run --dart-define=API_BASE_URL=http://<ip-van-je-pc>:8083`.
