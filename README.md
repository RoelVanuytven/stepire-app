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
| Kaart       | Spelkaart met de straten in de kleur van hun eigenaar                   | plakje 3 |
| Wandelingen | Wandeling starten; eigen wandelingen bekijken, aanpassen, verwijderen   | plakje 4 |
| Rankings    | Rijk en punten per straat, deelgemeente en gemeente; zoeken en filteren | plakje 5 |
| Groepen     | Groepen aanmaken, aanpassen, verwijderen, aansluiten                    | plakje 5 |
| Profiel     | Inloggen, eigen gegevens; nu: verbindingstest met de server             | plakje 2 |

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
  viewmodels/      zoeken, filteren, sorteren
test/              zelfde indeling als lib/
```

Regels: geen API-aanroepen of spellogica in widgets, één klasse per bestand, hoogstens ±250
regels per bestand.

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

## CI

[`main-flow.yml`](.github/workflows/main-flow.yml) draait bij elke pull request en bij elke push
naar `main`: analyse, opmaakcontrole, tests en een debug-APK die je bij de run kan downloaden.

## Meewerken

Zie [CONTRIBUTING.md](CONTRIBUTING.md). Voor AI-agents: [AGENTS.md](AGENTS.md).

## Licentie

[MIT](LICENSE)
