# Design system van Stepire

Eén plaats voor alle afspraken over het uiterlijk van de app. Wie een scherm bouwt, gebruikt
enkel wat hier staat: kleuren, afstanden en tekststijlen uit de code-tokens, en waar het kan een
bestaande widget in plaats van een nieuwe.

## 1. Kleuren (`lib/config/app_colors.dart`)

| Token                    | Waarde    | Gebruik                                       |
| ------------------------ | --------- | --------------------------------------------- |
| `AppColors.terracotta`   | `#C4552D` | Hoofdkleur: titelbalk, knoppen, eigen straten |
| `AppColors.ochre`        | `#D9A441` | Beloningen, gekozen tab in de navigatiebalk   |
| `AppColors.ink`          | `#23302A` | Tekst, meldingen onderaan (SnackBar)          |
| `AppColors.parchment`    | `#F2ECE1` | Achtergrond van elk scherm                    |
| `AppColors.sage`         | `#8FA58C` | Tegenstanders                                 |
| `AppColors.plum`         | `#8A6A88` | Tegenstanders en verenigingen                 |
| `AppColors.playerColors` | 8 kleuren | Waaruit een speler zijn kleur kiest           |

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

Material 3-tekststijlen via `Theme.of(context).textTheme`:

| Stijl         | Gebruik                                |
| ------------- | -------------------------------------- |
| `titleLarge`  | Titel van een blok, naam van de speler |
| `titleMedium` | Tussentitel, cijfers                   |
| `bodyLarge`   | Inleidende tekst                       |
| `bodyMedium`  | Gewone tekst                           |
| `bodySmall`   | Bijschrift, uitleg onder een cijfer    |

Het woordmerk (Archivo Black) is een afbeelding: `assets/logo/stepire-wordmark.png`.

## 4. Thema (`lib/config/app_theme.dart`)

Het thema legt vast hoe de standaardonderdelen eruitzien, zodat een scherm dat niet zelf hoeft
te doen: titelbalk in terracotta, witte kaarten, invoervelden met rand en witte vulling, knoppen
over de volle breedte en minstens 48 hoog, zwevende meldingen onderaan, witte dialogen.

## 5. Componenten (`lib/widgets/`)

Liever een eigen widget dan alles in één pagina: een pagina zet widgets samen en regelt wat er
gebeurt; hoe iets eruitziet, zit in de widget.

| Widget                 | Wat                                                          |
| ---------------------- | ------------------------------------------------------------ |
| `FormPageWidget`       | Vaste opbouw van een formulierscherm                         |
| `AppTextFieldWidget`   | Invoerveld met label, icoon, toetsenbord en validatiemelding |
| `PrimaryButtonWidget`  | Hoofdknop met laadtoestand                                   |
| `ColorPickerWidget`    | Kleur kiezen uit de spelerskleuren                           |
| `ConfirmDialogWidget`  | Bevestiging vragen (verwijderen, uitloggen)                  |
| `ActionTileWidget`     | Eén actie in een lijst                                       |
| `ProfileActionsWidget` | De acties van het profiel                                    |
| `ProfileHeaderWidget`  | Kaart met speler, rijk en punten                             |
| `PlayerAvatarWidget`   | Bolletje in de kleur van de speler                           |
| `StatWidget`           | Cijfer met icoon en uitleg                                   |
| `BrandHeaderWidget`    | Logo met slogan                                              |
| `LoadingWidget`        | Laadindicator met tekst                                      |
| `MessageWidget`        | Fout, lege lijst of "komt nog"                               |
| `BackendStatusWidget`  | Is de server bereikbaar?                                     |
| `ComingSoonWidget`     | Scherm dat nog gebouwd wordt                                 |
| `AuthGateWidget`       | Kiest tussen welkomscherm en app                             |
| `AuthScopeWidget`      | Geeft het AuthViewModel door                                 |

## 6. Vaste patronen

- **Elk scherm**: `Scaffold` met `AppBar` (titel) en `SafeArea`.
- **Formulier**: `Form` + `GlobalKey<FormState>`; validatie bij het veld; knop uit tijdens het
  versturen; resultaat in een `SnackBar`.
- **Lijst**: vier toestanden: laden (`LoadingWidget`), fout en leeg (`MessageWidget`), gevuld.
- **Verwijderen**: altijd eerst `ConfirmDialogWidget.show(...)`.
- **Toegankelijkheid**: tapdoelen minstens 48 x 48, `tooltip` op icoonknoppen,
  `semanticLabel` op afbeeldingen.
