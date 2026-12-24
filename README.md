# Stepire – app

**Wandel. Verover. Regeer.** Stepire is een strategiespel op de echte kaart: je speelt door te
wandelen. Elke straat waar je door wandelt levert punten op; wie de meeste punten in een straat
heeft, kleurt ze in zijn kleur.

Dit is de Flutter-app (Android eerst). De backend staat in
[stepire-backend](https://github.com/RoelVanuytven/stepire-backend).

Groepsproject voor _Advanced Programming Topics & Mobile Development_ (Thomas More).

## Schermen

Onderaan een `NavigationBar` met vijf hoofdschermen; detail- en formulierschermen openen met een
`AppBar` en terugknop. Samen 20 schermen.

| Scherm                         | Wat                                                                                                                                                                                                                                                                                                 |
| ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Kaart**                      | Spelkaart van heel België met de straten in de kleur van hun eigenaar; zoekveld voor een gemeente; straat aantikken = ranking en straatverhaal; gouden straten (x3), jarige straten, radar, weer van nu, schatkist, _Plan een lus_ (vrije lengte of puntendoel, gesproken route), _Start wandeling_ |
| **Wandelingen**                | Eigen wandelingen: zoeken op naam, sorteren op datum of punten; melding als er wandelingen op netwerk wachten                                                                                                                                                                                       |
| **Rankings**                   | Rijk of punten per straat, deelgemeente, gemeente, provincie of land (titels Eigenaar, Baron, Burgemeester, Gouverneur, Koning), podium top 3, lang drukken = naam melden, zoeken op spelersnaam; tab _Verenigingen_                                                                                |
| **Groepen**                    | Groepen zoeken, _Mijn groepen_, groep maken                                                                                                                                                                                                                                                         |
| **Profiel**                    | Rijk en punten, rijk per gemeente (%), schild, badges, privacyzone, offline gemeenten, naam en kleur aanpassen, uitloggen, account verwijderen                                                                                                                                                      |
| Opnemen                        | Wandeling opnemen (ook met vergrendeld scherm), melding als het toestel niet kan meetellen: straten onder je spoor, huidige straat met %, puntenschatting, pauze, weerbonus, groepswandeling, gesproken route                                                                                       |
| Resultaat                      | Punten met opbouw (basis, volledig, ontdekken, weer, groep, schatkist), veroverde straten, _Deel je wandeling_                                                                                                                                                                                      |
| Wandeling, Wandeling aanpassen | Detail met spoor en straten; naam en notitie aanpassen; verwijderen met bevestiging                                                                                                                                                                                                                 |
| Groep, Groep maken/aanpassen   | Leden, aansluiten, verlaten, aanpassen en verwijderen (eigenaar, met bevestiging), _Start groepswandeling_                                                                                                                                                                                          |
| Groepswandeling                | QR-code en code van 6 tekens, wie wandelt mee en wie is aanwezig                                                                                                                                                                                                                                    |
| Meldingen                      | Straat verloren, schild verdiend of gebruikt, schatkist gevonden, jubileum morgen, voorstel goed- of afgekeurd                                                                                                                                                                                      |
| Straatverhaal                  | Naar wie of wat de straat genoemd is (OpenStreetMap, Wikidata, Wikipedia), jarige dagen (x3, x5 bij een rond jubileum); op slot tot je de straat wandelde; zonder verhaal: _Stel het voor_ of MapComplete                                                                                           |
| Verhaal voorstellen            | Formulier: genoemd naar (verplicht), Wikidata-id en uitleg; een beheerder keurt goed (badge Geschiedschrijver)                                                                                                                                                                                      |
| Welkom, Registreren, Inloggen  | Eerste schermen; registreren met validatie en de 13+-vraag                                                                                                                                                                                                                                          |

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

Tegen de online backend (**<https://152-70-59-254.sslip.io>**, Oracle Cloud, HTTPS), ook voor
een APK op een echte gsm:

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
  viewmodels/      toestand van een scherm, zoeken, filteren en sorteren (ChangeNotifier)
test/              zelfde indeling als lib/ (+ helpers/ met nagemaakte backend en opslag)
docs/              design system, architectuur, gebruikte API-endpoints
```

Meer uitleg: [architectuur](docs/architecture.md) (lagen, stromen, toestanden) en
[API](docs/api.md) (welke serviceklasse welk endpoint gebruikt; de app gebruikt alle 36).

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
   │           ├─ StreetTilesViewModel vakken laden: geheugen/gsm eerst, dan de server
   │           └─ MapService        /map/municipalities en /map/streets?bbox= (ETag)
   │                └─ StreetTileCacheService  vakken in het geheugen en op de gsm
   └─ MapViewWidget
        ├─ GameMapWidget            flutter_map zonder kaarttegels
        │    ├─ StreetLayerWidget   straten als lijnen in de kleur van de eigenaar
        │    ├─ StreetNameLayerWidget straatnamen langs de straat (vanaf zoom 15)
        │    └─ PlayerMarkerWidget
        ├─ MapStatusWidget          "Straten laden…" / "Niet alle straten geladen"
        ├─ MapCoverageBannerWidget  "Een deel van de kaart wordt nog ingeladen"
        ├─ MunicipalityPickerWidget zoekveld: naar een Belgische gemeente springen
        └─ MapNoticeWidget          geen straten hier, of de buurt wordt nog ingeladen
```

- **Zelf getekende kaart**: `flutter_map` tekent enkel onze straten op een effen achtergrond. Er
  worden geen kaarttegels van OpenStreetMap gedownload.
- **Laden in ringen**: de kaart is verdeeld in vakken van ongeveer 1 km (`MapTile`). Eerst komt
  het vak van de speler, dan de 8 errond, dan de 16 daarrond. Een vak wordt maar één keer
  opgehaald; wie de kaart versleept, laadt enkel de nieuwe vakken bij. Elk vak verschijnt zodra
  het binnen is, en de straten wachten niet op de lijst gemeenten.
- **Snel met traag internet** (`StreetTileCacheService`): elk vak blijft in het geheugen en op de
  gsm (30 dagen, hoogstens 800 vakken). Bij het openen van de kaart, een wandeling of het opnemen
  staan de straten er meteen; een vak ouder dan 2 minuten wordt daarna stil ververst met de ETag
  (`If-None-Match`): niets veranderd = 304 zonder inhoud. Na een wandeling wordt alles ververst
  (nieuwe kleuren). Ook de gemeentelijst wordt bewaard en met een ETag ververst.
- **Wandeling openen**: alle vakken langs het spoor, ook tussen twee punten van een ingekort spoor
  (`MapTile.alongTrack`), met _Straten laden…_ bovenaan de kaart.
- **Je eigen route**: bij een bewaarde wandeling zijn de straten grijs (`showOwners: false`) en
  staat je route als dikke lijn in jouw kleur op de kaart, met begin en einde
  (`RouteEndpointWidget`). Op de spelkaart en tijdens het opnemen blijven de kleuren van de
  eigenaars.
- **Straatnamen** (`StreetNameLayerWidget`, `StreetLabel.place`): op de spelkaart, bij een
  wandeling en tijdens het opnemen, vanaf zoom 15 (meteen bij het openen). De naam staat langs de straat en nooit
  ondersteboven; enkel als de straat lang genoeg is, en namen die elkaar zouden raken vallen weg.
- **Locatie**: de app legt eerst uit waarom ze de plaats vraagt en toont pas daarna de vraag van
  Android. Weigeren kan: de kaart opent dan op een gemeente.
- **Eigenaars**: de backend stuurt de kleur van de eigenaar mee per straat; vrije straten zijn
  dun en in de omlijningskleur van het thema.
- **Offline**: in Profiel kan je een gemeente downloaden. Zonder netwerk tekenen kaart en
  opnemen dan de bewaarde straten.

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
- **Na een wandeling** laden de kaart, de lijst en het profiel opnieuw (`GameEventsViewModel`),
  zodat veroverde straten meteen kleuren en rijk en punten kloppen. Het profiel laadt ook opnieuw
  bij het openen van het tabblad Profiel.
- **Server niet bereikbaar bij Stoppen**: de wandeling gaat in een wachtrij op de gsm (`WalkQueue`)
  en wordt vanzelf verstuurd (bij het openen van de app en daarna om de 2 minuten). Dat geldt voor
  geen netwerk, een server die even weg of overbelast is (5xx, 429) en een verlopen token (401);
  enkel een wandeling die de server zelf weigert (bv. te lang), gaat uit de wachtrij. Bewaren wacht
  tot 60 seconden op het antwoord (`WalkService.saveTimeout`): de server rekent dan de punten uit, en
  wie te vroeg opgeeft en opnieuw verstuurt, krijgt de wandeling twee keer.

## Rankings, groepen en extra's

- **Rankings**: `RankingsViewModel` zoekt (na 300 ms), filtert op niveau en sorteert op rijk of
  punten; een melding bij geen resultaten. Tab _Verenigingen_: maandscore of kaartstand.
- **Groepen** (volledige CRUD): maken en aanpassen met validatie, verwijderen en verlaten met
  bevestiging, aansluiten. De lijst werkt zich bij na elke wijziging.
- **Groepswandeling**: een lid start, de app toont een QR-code en een code; anderen tikken _Ik
  wandel mee_. Tijdens het opnemen stuurt `GroupWalkPinger` om de minuut de plaats; samen
  wandelen geeft x1,2 tot x1,5.
- **Meldingen, schild, schatkist**: knop op de kaart, schild in Profiel, schatkist op
  de kaart (+50).
- **Lusplanner**: kies 2, 4 of 6 km; de backend stelt hoogstens 3 lussen voor met de verwachte
  punten. De gekozen lus staat op de kaart en loopt mee tijdens het opnemen.
- **Pushmeldingen** (Firebase Cloud Messaging): na het inloggen meldt de app de gsm aan
  (`PushService`, `POST /notifications/devices`), bij uitloggen af. De gegevens van het
  Firebase-project komen bij het bouwen binnen met `--dart-define` (`FirebaseConfig`, in de CI uit
  het geheim `GOOGLE_SERVICES_JSON` van GitHub); zonder staat push uit en blijven de meldingen in de lijst. Een melding
  die binnenkomt terwijl de app open is, verschijnt onderaan het scherm.
- **Live in de vaste melding**: tijdens het opnemen toont de melding van Android (ook op het
  vergrendelscherm) je kilometers en de geschatte punten, bv. "2,3 km · ongeveer 184 punten"
  (kanaal `stepire/recording` in `MainActivity.kt`, `LiveNotificationUpdater`).
- **Straatverhalen en jarige straten**: knop _Straatverhaal_ bij een straat op de kaart; een
  taart op de kaart bij een straat die vandaag jarig is (x3, bij 100, 150, 200 … jaar x5, ook
  tijdens het opnemen); links naar Wikipedia en MapComplete openen in de browser (`LinkService`,
  url_launcher).
- **Could-items**: 10 badges met vordering, gouden straten (x3, elke dag andere), rankings
  per provincie en land, het radarbeeld op de kaart, een privacyzone van 200 m rond je huis
  (enkel op de gsm), een spelersnaam melden en een QR-link die de app meteen opent
  (`stepire://groepswandeling/<code>`).
- **Gesproken route** (gsm in je zak): met een gekozen lus zegt de app de afslagen ("Over 60
  meter linksaf: Kerkstraat", "Nu linksaf, Kerkstraat"), of je van de lus af bent en wanneer je
  terug bent aan je vertrekpunt; altijd ook start, pauze, elke kilometer en een straat die je
  voor 90% gewandeld hebt. Spraakmotor van de gsm (`flutter_tts`, Nederlands, offline), muziek
  wordt even stiller. Knop aan/uit in de balk boven Start (`VoiceGuideBarWidget`,
  `VoiceGuideViewModel`, `LoopNavigator`, `VoicePhrases`). De afslagen komen van de backend
  (`instructions` in `GET /map/loops`, contract 0.16.0).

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

### Updates naar de gsm

De app werkt zichzelf bij, ook als de speler daar niet aan denkt:

| Wat veranderde                                        | Hoe het op de gsm komt                                                                                                                                                                                                                                                            | Geheimen nodig                                       |
| ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------- |
| Enkel Dart-code (bijna alles)                         | **Shorebird-patch**: de CI maakt een patch, de app haalt die bij het starten op en gebruikt ze vanaf de volgende start. Niemand moet iets doen                                                                                                                                    | `SHOREBIRD_TOKEN` + `shorebird.yaml` + vaste sleutel |
| Native code, plugins, rechten, assets, Flutter-versie | **Nieuwe APK** + `version.json` op de releasepagina. De app ziet bij het starten en bij het terugkeren dat er een nieuwere build is en toont het scherm _Nieuwe versie nodig_ (niet over te slaan): downloaden met %, nakijken met SHA-256, dan het installatiescherm van Android | vaste sleutel                                        |

- De CI beslist zelf: een patch tenzij Shorebird weigert (code 70 = native code of assets
  veranderd), dan een nieuwe APK. Buildnummer = nummer van de CI-run.
- `version.json`: `build`, `minBuild` (oudere builds moeten bijwerken), `name`, `apkUrl`, `sha256`,
  `shorebird`. Enkel gepubliceerd met de vaste sleutel, anders kan de nieuwe APK niet over de oude.
- Code: `UpdateConfig`, `AppUpdateService` (+ `OtaApkInstallService` met het pakket `ota_update`),
  `AppUpdateViewModel`, `UpdateGateWidget`, `UpdatePage`. Een lokale build (`APP_BUILD` = 0) kijkt
  niet.
- De eerste keer vraagt Android of Stepire apps mag installeren (_Toestaan van deze bron_).
- Shorebird eenmalig instellen: geheim `SHOREBIRD_TOKEN` (API-sleutel van console.shorebird.dev),
  dan de workflow _Shorebird init_ starten en `shorebird.yaml` (+ asset in `pubspec.yaml`) via een
  pull request toevoegen.

Met de hand kan hetzelfde: `flutter build apk --release --dart-define=API_BASE_URL=https://152-70-59-254.sslip.io`
en het bestand `build/app/outputs/flutter-apk/app-release.apk` naar je gsm kopiëren.

Voor een demo: Grafana (monitoring van de backend) staat op
<https://152-70-59-254.sslip.io/grafana/> (met login), demodata maak je met `deploy/demo-data.py`
van de backend.

## Vereisten van de opdracht

| Vereiste                                                            | Waar in de app                                                                            |
| ------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| Minstens 5 schermen met titel, navigatie                            | 18 schermen, `NavigationBar` met 5 hoofdschermen, `AppBar` overal                         |
| Eigen API: tonen, toevoegen, aanpassen, verwijderen met bevestiging | wandelingen en groepen (`WalkService`, `GroupService`, `ConfirmDialogWidget`)             |
| Serviceklassen, serveradres centraal                                | `lib/services/`, `lib/config/api_config.dart`                                             |
| Modelklassen                                                        | `lib/models/` (`fromJson` / `toJson`, optionele velden)                                   |
| Formulieren met validatie                                           | registreren, inloggen, profiel, wandeling, groep (`Validators`)                           |
| Laden, leeg, fouten                                                 | vier toestanden per lijst (`LoadingWidget`, `MessageWidget`)                              |
| Consistent thema                                                    | Material 3, `AppTheme`, `AppColors`, `AppSpacing`, [design system](docs/design-system.md) |
| Zoeken + filter of sortering                                        | Rankings (zoeken, niveau, rijk/punten) en Wandelingen (zoeken, datum/punten)              |
| Aan- en afmelden, backend controleert                               | eigen auth-service met JWT; token in `flutter_secure_storage`                             |
| models/pages/widgets/services, min. 4 eigen widgets                 | 71 eigen widgets, zie het design system                                                   |
| Geen geheimen in de app of Git                                      | geen sleutels in de code; gitleaks in de CI                                               |
| App op een echte gsm, backend gehost                                | testversie hierboven; backend op Oracle Cloud                                             |

## CI

[`main-flow.yml`](.github/workflows/main-flow.yml) draait bij elke pull request en bij elke push
naar `main`: analyse, opmaakcontrole, tests en een debug-APK die je bij de run kan downloaden. Na
een push naar `main` maakt de job `online-apk` ook de testversie voor de gsm (zie hierboven).
[`security.yml`](.github/workflows/security.yml) zoekt geheimen (gitleaks) en kwetsbare pakketten
(Trivy op `pubspec.lock`). Dependabot houdt de pakketten en de Actions bij.

## AI-gebruik

Hoe we agentic AI (Claude) gebruikt hebben, staat in het
[AI-document](https://github.com/RoelVanuytven/stepire-backend/blob/main/docs/Stepire-AI-gebruik.docx)
in de backend-repo. AI-agents vinden hun afspraken in [AGENTS.md](AGENTS.md).

## Meewerken

Zie [CONTRIBUTING.md](CONTRIBUTING.md). Voor AI-agents: [AGENTS.md](AGENTS.md).

## Licentie

[MIT](LICENSE)
