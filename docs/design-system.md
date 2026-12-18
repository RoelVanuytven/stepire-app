# Design system van Stepire

Eén plaats voor alle afspraken over het uiterlijk van de app. Wie een scherm bouwt, gebruikt
enkel wat hier staat: kleuren, afstanden en tekststijlen uit de code-tokens, en waar het kan een
bestaande widget in plaats van een nieuwe.

## 1. Kleuren (`lib/config/app_colors.dart`)

Twee lagen, zoals in de les (primitives en tokens):

| Primitive (huisstijl)  | Waarde    | Gebruik                                               |
| ---------------------- | --------- | ----------------------------------------------------- |
| `AppColors.terracotta` | `#C4552D` | Logo en woordmerk                                     |
| `AppColors.ochre`      | `#D9A441` | Decoratie: streep onder de gekozen tab, navigatiebalk |
| `AppColors.ink`        | `#23302A` | Tekst, meldingen onderaan (SnackBar)                  |
| `AppColors.parchment`  | `#F2ECE1` | Achtergrond van elk scherm                            |
| `AppColors.sage`       | `#8FA58C` | Enkel als oude spelerskleur (wordt `sageDeep`)        |
| `AppColors.plum`       | `#8A6A88` | Tegenstanders en verenigingen                         |

| Token (thema)            | Verwijst naar                                            | Contrast                                      |
| ------------------------ | -------------------------------------------------------- | --------------------------------------------- |
| `colorScheme.primary`    | `terracottaDeep` `#B14D29`                               | wit erop 5,3 : 1; op perkament 4,5 : 1        |
| `colorScheme.secondary`  | `ochreDeep` `#986E1E`                                    | icoon op perkament 3,9 : 1; wit erop 4,6      |
| `colorScheme.onSurface`  | `ink`                                                    | op perkament 11,7 : 1                         |
| `AppColors.playerColors` | 8 kleuren (`terracottaDeep`, `ochreDeep`, `sageDeep`, …) | lijn op perkament ≥ 3 : 1; wit erop ≥ 4,5 : 1 |

`AppColors.fromHex` zet de oude, te lichte spelerskleuren die nog op de server staan (`#C4552D`,
`#D9A441`, `#8FA58C`) om naar hun donkere tint. `test/config/contrast_test.dart` controleert alle
combinaties (WCAG 2.2 AA): faalt een test, dan is een nieuwe kleur niet leesbaar genoeg.

Regels:

- Widgets vragen kleuren op via `Theme.of(context).colorScheme`, nooit met een vaste waarde.
- Fouten en verwijderen gebruiken `colorScheme.error`.
- Kleur is nooit de enige aanwijzing: een keuze krijgt ook een vinkje, een fout ook een tekst.

## 2. Afstanden (`lib/config/app_spacing.dart`)

Veelvouden van 4. Geen losse getallen in widgets.

| Token            | Waarde | Gebruik                                      |
| ---------------- | ------ | -------------------------------------------- |
| `AppSpacing.xs`  | 4      | Tussen een icoon en zijn tekst               |
| `AppSpacing.sm`  | 8      | Tussen elementen die bij elkaar horen        |
| `AppSpacing.md`  | 12     | Tussen knoppen onder elkaar                  |
| `AppSpacing.lg`  | 16     | Rand van een scherm of kaart; tussen velden  |
| `AppSpacing.xl`  | 24     | Rand van een formulierscherm; tussen groepen |
| `AppSpacing.xxl` | 32     | Voor de hoofdknop; tussen grote blokken      |

Daarnaast: `AppSpacing.maxFormWidth` (420) en `AppSpacing.minTapTarget` (48).

## 3. Typografie

Eigen typescale (`lib/config/app_typography.dart`): basis 16 px, ratio ±1,25, één lettertype
(Roboto). Zes groottes; de hiërarchie komt uit grootte en gewicht. Widgets gebruiken altijd
`Theme.of(context).textTheme`, nooit een losse `fontSize`.

| Rol     | Grootte | Regelhoogte | Stijlen in de code                       | Gebruik                             |
| ------- | ------- | ----------- | ---------------------------------------- | ----------------------------------- |
| H1      | 32      | 1,25        | `headlineLarge`                          | Groot cijfer, resultaat             |
| H2      | 24      | 1,25        | `headlineMedium`, `headlineSmall`        | Titel van een scherm of resultaat   |
| H3      | 20      | 1,3         | `titleLarge`                             | Titel van een blok, naam speler     |
| Body    | 16      | 1,5         | `bodyLarge`, `titleMedium` (vet)         | Inleidende tekst, tussentitel       |
| Compact | 14      | 1,45        | `bodyMedium`, `titleSmall`, `labelLarge` | Gewone tekst in lijsten, knoppen    |
| Small   | 12      | 1,4         | `bodySmall`, `labelMedium`, `labelSmall` | Bijschrift, uitleg onder een cijfer |

`test/config/typography_test.dart` controleert dat elke stijl een grootte uit de schaal heeft.

Het woordmerk (Archivo Black) is een afbeelding: `assets/logo/stepire-wordmark.png`.

## 4. Thema (`lib/config/app_theme.dart`)

Het thema legt vast hoe de standaardonderdelen eruitzien, zodat een scherm dat niet zelf hoeft
te doen: titelbalk in terracotta, witte kaarten, invoervelden met rand en witte vulling, knoppen
over de volle breedte en minstens 48 hoog, zwevende meldingen onderaan, witte dialogen.

## 5. Componenten (`lib/widgets/`)

Liever een eigen widget dan alles in één pagina: een pagina zet widgets samen en regelt wat er
gebeurt; hoe iets eruitziet, zit in de widget.

| Widget                        | Wat                                                                    |
| ----------------------------- | ---------------------------------------------------------------------- |
| `FormPageWidget`              | Vaste opbouw van een formulierscherm                                   |
| `AppTextFieldWidget`          | Invoerveld met label, icoon, toetsenbord en validatiemelding           |
| `PrimaryButtonWidget`         | Hoofdknop met laadtoestand                                             |
| `ColorPickerWidget`           | Kleur kiezen uit de spelerskleuren                                     |
| `ConfirmDialogWidget`         | Bevestiging vragen (verwijderen, uitloggen)                            |
| `ActionTileWidget`            | Eén actie in een lijst                                                 |
| `ProfileActionsWidget`        | De acties van het profiel                                              |
| `ProfileHeaderWidget`         | Kaart met speler, rijk en punten                                       |
| `PlayerAvatarWidget`          | Bolletje in de kleur van de speler                                     |
| `StatWidget`                  | Cijfer met icoon en uitleg                                             |
| `BrandHeaderWidget`           | Logo met slogan                                                        |
| `LoadingWidget`               | Laadindicator met tekst                                                |
| `MessageWidget`               | Fout, lege lijst of "komt nog"                                         |
| `BackendStatusWidget`         | Is de server bereikbaar?                                               |
| `SearchFieldWidget`           | Zoekveld met wisknop, met eigen label (wandelingen, rankings, groepen) |
| `RankingFiltersWidget`        | Niveau (straat, deelgemeente, gemeente) en rijk of punten              |
| `AreaPickerWidget`            | Gemeente en deelgemeente kiezen voor een ranking                       |
| `RankingStreetLabelWidget`    | De straat van een ranking, of uitleg hoe je er een kiest               |
| `RankingTileWidget`           | Eén speler in een ranking: plaats, kleur, naam, titel                  |
| `RankingListWidget`           | De gevulde ranking, trek om te verversen                               |
| `GroupFilterWidget`           | Alle groepen of enkel mijn groepen                                     |
| `GroupTileWidget`             | Eén groep in de lijst: naam, eigenaar, leden, lid of niet              |
| `GroupListWidget`             | De gevulde groepenlijst, trek om te verversen                          |
| `GroupHeaderWidget`           | Kaart met naam, uitleg, eigenaar en aantal leden                       |
| `GroupMembersWidget`          | De leden met hun kleur, eigenaar eerst                                 |
| `GroupMembershipButtonWidget` | Aansluiten of verlaten (de eigenaar ziet uitleg)                       |
| `WeatherBonusChipWidget`      | Weerbonus van een wandeling (regen of vrieskou x1,5)                   |
| `ComingSoonWidget`            | Scherm dat nog gebouwd wordt                                           |
| `GameMapWidget`               | De spelkaart: effen achtergrond, straten, speler                       |
| `StreetLayerWidget`           | Tekent de straten in de kleur van hun eigenaar                         |
| `PlayerMarkerWidget`          | De speler op de kaart                                                  |
| `MapViewWidget`               | De kaart met alles erbovenop (balk, knoppen, melding)                  |
| `MapStatusWidget`             | Balk op de kaart: straten laden of niet alles geladen                  |
| `MapNoticeWidget`             | Kaartje met een melding boven op de kaart                              |
| `MunicipalityPickerWidget`    | Knoppen om naar een gemeente te springen                               |
| `RecenterButtonWidget`        | Knop "naar mijn plaats"                                                |
| `StreetInfoWidget`            | Paneel met naam, lengte, eigenaar en knop naar de ranking              |
| `LocationPermissionWidget`    | Uitleg waarom de app de locatie vraagt                                 |
| `MapAttributionWidget`        | Bronvermelding OpenStreetMap                                           |
| `AuthGateWidget`              | Kiest tussen welkomscherm en app                                       |
| `AuthScopeWidget`             | Geeft het AuthViewModel door                                           |

## 6. De spelkaart

De kaart is zelf getekend: geen kaarttegels van OpenStreetMap, enkel wat bij het spel hoort.

| Onderdeel         | Hoe het eruitziet                                                           |
| ----------------- | --------------------------------------------------------------------------- |
| Achtergrond       | `colorScheme.surface` (perkament), effen                                    |
| Vrije straat      | `colorScheme.outline`, 3 px, lichte rand                                    |
| Veroverde straat  | kleur van de eigenaar (`AppColors.fromHex`), 5 px, lichte rand              |
| Jouw straat       | jouw kleur, 7 px, donkere rand, boven de andere straten; legende linksboven |
| Speler            | bolletje van 24 px in zijn kleur met witte rand                             |
| Balk en meldingen | witte `Card` boven op de kaart                                              |
| Bronvermelding    | "© OpenStreetMap-bijdragers", linksonder, `bodySmall`                       |

- De maten van de kaart staan in `lib/config/map_config.dart` (zoom, dikte van de lijnen, aantal
  ringen), niet in de widgets.
- Een veroverde straat is dikker én gekleurd, je eigen straat het dikst met een donkere rand: kleur is niet de enige aanwijzing.
- Eén primaire knop per scherm: op de kaart is _Start wandeling_ de enige gevulde knop.
- Het noorden blijft boven (draaien staat uit).
- Vier toestanden, zoals bij een lijst: laden (`LoadingWidget`, daarna `MapStatusWidget`), fout
  (`MessageWidget` of de balk met "Opnieuw"), leeg (`MapNoticeWidget`), gevuld.
- De locatie wordt pas gevraagd na een scherm met uitleg (`LocationPermissionWidget`); de speler
  kan altijd verder zonder.
- Het spoor van een wandeling is een lijn in `colorScheme.primary`, 5 px, op dezelfde effen
  achtergrond.

## 7. Getallen en tijd (`lib/config/formatters.dart`)

| Methode               | Voorbeeld                               |
| --------------------- | --------------------------------------- |
| `Formatters.distance` | `850 m`, `2,3 km`                       |
| `Formatters.clock`    | `7:05`, `1:05:09` (tijdens het opnemen) |
| `Formatters.duration` | `42 min`, `1 u 05`                      |
| `Formatters.dateTime` | `14 dec. 17:05`                         |

## 8. Vaste patronen

- **Elk scherm**: `Scaffold` met `AppBar` (titel) en `SafeArea`.
- **Formulier**: `Form` + `GlobalKey<FormState>`; validatie bij het veld; knop uit tijdens het
  versturen; resultaat in een `SnackBar`.
- **Lijst**: vier toestanden: laden (`LoadingWidget`), fout en leeg (`MessageWidget`), gevuld.
- **Verwijderen**: altijd eerst `ConfirmDialogWidget.show(...)`.
- **Toegankelijkheid**: tapdoelen minstens 48 x 48, `tooltip` op icoonknoppen,
  `semanticLabel` op afbeeldingen.
