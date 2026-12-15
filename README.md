# Stepire – app

**Wandel. Verover. Regeer.** Stepire is een strategiespel op de echte kaart: je speelt door te
wandelen. Elke straat waar je door wandelt levert punten op; wie de meeste punten in een straat
heeft, kleurt ze in zijn kleur.

Dit is de Flutter-app (Android eerst). De backend staat in
[stepire-backend](https://github.com/RoelVanuytven/stepire-backend).

Groepsproject voor _Advanced Programming Topics & Mobile Development_ (Thomas More).

## Schermen

| Scherm      | Wat                                                                     | Status   |
| ----------- | ----------------------------------------------------------------------- | -------- |
| Kaart       | Spelkaart met de straten in de kleur van hun eigenaar                   | klaar    |
| Wandelingen | Wandeling starten; eigen wandelingen bekijken, aanpassen, verwijderen   | klaar    |
| Rankings    | Rijk en punten per straat, deelgemeente en gemeente; zoeken en filteren | plakje 5 |
| Groepen     | Groepen aanmaken, aanpassen, verwijderen, aansluiten                    | plakje 5 |
| Profiel     | Eigen gegevens, naam en kleur aanpassen, uitloggen, account verwijderen | klaar    |
| Welkom      | Eerste scherm als je niet ingelogd bent                                 | klaar    |
| Registreren | Account aanmaken met validatie en de 13+-vraag                          | klaar    |
| Inloggen    | Inloggen met e-mailadres en wachtwoord                                  | klaar    |

## Snel starten

Nodig: Flutter 3.44.0, Android Studio (emulator) of een Android-gsm.

```bash
git clone https://github.com/RoelVanuytven/stepire-app.git
cd stepire-app
flutter pub get
flutter run
```

De app zoekt de backend standaard op `http://10.0.2.2:8083` (de gateway op je pc, gezien vanuit
de emulator). Een ander adres geef je mee bij het starten:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8083
```

Tegen de online backend (Oracle Cloud, HTTPS), ook voor een APK op een echte gsm:

```bash
flutter run --dart-define=API_BASE_URL=https://152-70-59-254.sslip.io
flutter build apk --dart-define=API_BASE_URL=https://152-70-59-254.sslip.io
```

Alle mogelijkheden staan in [`.env.example`](.env.example).

## Structuur

```text
lib/
  main.dart        startpunt
  app.dart         MaterialApp met het thema
  config/          serveradres, kleuren, thema
  models/          gegevens (fromJson / toJson)
  services/        alle API-aanroepen (ApiClient, ...Service)
  pages/           één scherm per bestand
  widgets/         herbruikbare onderdelen
  viewmodels/      toestand van een scherm (AuthViewModel, MapViewModel), later zoeken en filteren
test/              zelfde indeling als lib/ (+ helpers/ met nagemaakte backend en opslag)
```

## Inloggen

```text
StepireApp ── AuthScopeWidget (geeft het AuthViewModel door)
                 └─ AuthGateWidget
                      ├─ onbekend    → laadscherm
                      ├─ uitgelogd   → WelcomePage → RegisterPage / LoginPage
                      └─ ingelogd    → HomePage (navigatiebalk met de vijf schermen)
```

- **AuthViewModel** (`ChangeNotifier`) weet wie ingelogd is. Schermen roepen `login`, `register`,
  `updateProfile`, `logout` en `deleteAccount` aan; de `AuthGateWidget` wisselt vanzelf van scherm.
- **AuthService** doet de aanroepen (`/auth/register`, `/auth/login`, `/players/me`).
- Het **token** staat versleuteld op het toestel (`flutter_secure_storage`, Android Keystore) en
  gaat bij elk verzoek mee als `Authorization: Bearer <token>`. In de code of in Git staat geen
  enkel geheim.
- Weigert de backend het token (401), dan logt de app uit. Zonder netwerk blijf je ingelogd met
  het laatst bewaarde profiel.
- Formulieren valideren eerst in de app (`config/validators.dart`, zelfde regels als de backend);
  de backend controleert altijd opnieuw.

## Kaart

```text
MapPage ── MapViewModel (toestand: uitleg, laden, fout, kaart)
   │           ├─ LocationService   mag de app de plaats gebruiken? waar is de speler?
   │           └─ MapService        /map/municipalities en /map/streets?bbox=
   └─ MapViewWidget
        ├─ GameMapWidget            flutter_map zonder kaarttegels
        │    ├─ StreetLayerWidget   straten als lijnen in de kleur van de eigenaar
        │    └─ PlayerMarkerWidget
        ├─ MapStatusWidget          "Straten laden…" / "Niet alle straten geladen"
        ├─ MunicipalityPickerWidget naar Balen, Geel of Mol springen
        └─ MapNoticeWidget          geen straten op deze plaats
```

- **Zelf getekende kaart**: `flutter_map` tekent enkel onze straten op een effen achtergrond. Er
  worden geen kaarttegels van OpenStreetMap gedownload.
- **Laden in ringen**: de kaart is verdeeld in vakken van ongeveer 1 km (`MapTile`). Eerst komt
  het vak van de speler, dan de 8 errond, dan de 16 daarrond. Een vak wordt maar één keer
  opgehaald; wie de kaart versleept, laadt enkel de nieuwe vakken bij.
- **Locatie**: de app legt eerst uit waarom ze de plaats vraagt en toont pas daarna de vraag van
  Android. Weigeren kan: de kaart opent dan op een gemeente.
- **Eigenaars**: de backend stuurt de kleur van de eigenaar mee per straat. Tot plakje 4 (wandelen
  en scoren) zijn alle straten vrij.

## Wandelen

```text
WalksPage ── WalksViewModel (lijst, zoeken na 300 ms, sorteren, vier toestanden)
   ├─ Wandeling starten → RecordWalkPage ── RecordWalkViewModel
   │                         │   LocationService.trackPoints()  (om de 5 m, voorgrondservice)
   │                         └─ Stoppen → WalkService.createWalk → WalkResultPage
   └─ tik op een wandeling → WalkDetailPage ── WalkDetailViewModel
                               ├─ Aanpassen → EditWalkPage (naam, notitie)
                               └─ Verwijderen (met bevestiging; punten blijven)
```

- **Opnemen met vergrendeld scherm**: op Android meet de app als _voorgrondservice_ met een vaste
  melding ("Stepire neemt je wandeling op"). Zonder melding stopt Android de meting.
- **Afstand tijdens het wandelen** is een schatting; de server beslist wat meetelt (te snel,
  onnauwkeurig of een sprong telt niet).
- **Geen netwerk bij Stoppen**: de wandeling blijft in de app en kan opnieuw verstuurd worden.
  Antwoordt de score-service niet, dan bewaart de server de wandeling toch en volgen de punten
  later (`isPending`).
- **Na een wandeling** laadt de kaart opnieuw (`GameEventsViewModel`), zodat veroverde straten
  meteen kleuren. Het profiel toont rijk en punten uit de score-service.

Alle herbruikbare widgets, kleuren, afstanden en vaste patronen staan in het
[design system](docs/design-system.md).

## Commando's

| Doel                          | Commando                          |
| ----------------------------- | --------------------------------- |
| Pakketten ophalen             | `make setup` of `flutter pub get` |
| Tests                         | `make test` of `flutter test`     |
| Analyse en opmaak controleren | `make lint`                       |
| Code opmaken                  | `make format`                     |
| Starten                       | `make run` of `flutter run`       |

## Huisstijl

Terracotta `#C4552D` (jouw straten, knoppen), oker `#D9A441` (beloningen), inkt `#23302A`
(tekst), perkament `#F2ECE1` (achtergrond), salie `#8FA58C` en pruim `#8A6A88` (tegenstanders).
De kleuren staan in `lib/config/app_colors.dart`, het thema in `lib/config/app_theme.dart`.

## Testen op je gsm

Na elke merge op `main` bouwt GitHub een APK die met de online backend praat en zet die als los
bestand op de releasepagina [test-apk](https://github.com/RoelVanuytven/stepire-app/releases/tag/test-apk).

1. Open op je Android-gsm:
   <https://github.com/RoelVanuytven/stepire-app/releases/download/test-apk/stepire-test.apk>
2. Open het gedownloade bestand en sta _installeren uit onbekende bronnen_ toe voor je browser.
3. Start Stepire en maak een account.

Een nieuwere versie installeren: zolang er geen vaste sleutel is (geheim `ANDROID_KEYSTORE_BASE64`),
eerst de oude app verwijderen.

Met de hand kan hetzelfde: `flutter build apk --release --dart-define=API_BASE_URL=https://152-70-59-254.sslip.io`
en het bestand `build/app/outputs/flutter-apk/app-release.apk` naar je gsm kopiëren.

## CI

[`main-flow.yml`](.github/workflows/main-flow.yml) draait bij elke pull request en bij elke push
naar `main`: analyse, opmaakcontrole, tests en een debug-APK die je bij de run kan downloaden. Na
een push naar `main` maakt de job `online-apk` ook de testversie voor de gsm (zie hierboven).

## Meewerken

Zie [CONTRIBUTING.md](CONTRIBUTING.md). Voor AI-agents: [AGENTS.md](AGENTS.md).

## Licentie

[MIT](LICENSE)
