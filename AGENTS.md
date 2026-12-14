# AGENTS.md – context voor AI-agents

Stepire-app: Flutter 3.44 (Dart 3.12), Android eerst. Praat enkel met de API-gateway van
[stepire-backend](https://github.com/RoelVanuytven/stepire-backend); het contract staat daar in
`openapi.yaml`.

## Commando's

- Pakketten: `flutter pub get` · Tests: `make test` · Lint: `make lint` · Opmaken: `make format`

## Regels

- Mappen in `lib/`: `config`, `models`, `services`, `pages`, `widgets`, `viewmodels`.
- Geen API-aanroepen of spellogica in widgets of pages: API in `services` (via `ApiClient`),
  zoek- en filterlogica in `viewmodels`.
- Eén klasse of widget per bestand, hoogstens ±250 regels; splits grote widgetbomen op.
- Bestanden in snake_case; klassen eindigen op `Page`, `Widget`, `Service` of `ViewModel`.
- Altijd package-imports (`package:stepire_app/...`), `const` waar het kan, na elke `await`
  eerst `mounted` controleren voor `setState`.
- Kleuren en tekststijlen uit het thema (`Theme.of(context)`), nooit vaste waarden in widgets.
- Design system: zie `docs/design-system.md`. Afstanden uit `AppSpacing`, geen losse getallen.
  Liever een eigen widget dan een lange pagina: een pagina zet widgets samen.
- Elke lijst handelt vier toestanden af: laden, fout, leeg, gevuld.
- Geen state management-package: `setState` per scherm, `ChangeNotifier` waar nodig.
- Het serveradres staat enkel in `lib/config/api_config.dart`. Geen geheimen in de app of in Git.
- Branch + pull request per taak; `make lint` en `make test` moeten groen zijn.
