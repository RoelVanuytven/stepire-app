import 'package:flutter/material.dart';

/// Eén onderwerp op het scherm *Hoe werkt Stepire?*: een icoon, een korte
/// titel en uitleg in gewone taal.
class HelpTopic {
  const HelpTopic({
    required this.icon,
    required this.title,
    required this.text,
  });

  /// Icoon vooraan.
  final IconData icon;

  /// Korte titel, bv. 'Punten'.
  final String title;

  /// De uitleg.
  final String text;

  /// Alle spelregels, in de volgorde waarin een nieuwe speler ze nodig heeft.
  /// De getallen komen overeen met de regels van de score-service.
  static const List<HelpTopic> all = [
    HelpTopic(
      icon: Icons.directions_walk,
      title: 'Wandelen',
      text:
          'Tik op de kaart op Start wandeling en steek je gsm in je zak. '
          'Stepire neemt je wandeling op, ook met het scherm uit. Tik op '
          'Stoppen en bewaren als je terug bent.',
    ),
    HelpTopic(
      icon: Icons.star_outline,
      title: 'Punten',
      text:
          'Elke 10 meter in een straat is 1 punt. Wandel je minstens 90% '
          'van een straat, dan krijg je 25% extra. De eerste keer in een '
          'straat telt dubbel. Per dag tellen hoogstens 2 keer de lengte van '
          'een straat.',
    ),
    HelpTopic(
      icon: Icons.flag_outlined,
      title: 'Eigenaar van een straat',
      text:
          'Wie in een straat de meeste punten heeft, is de eigenaar: de '
          'straat kleurt in zijn kleur. Bij gelijke stand blijft wie er eerst '
          'was. Op de kaart zijn jouw straten het dikst, met een donkere rand.',
    ),
    HelpTopic(
      icon: Icons.castle_outlined,
      title: 'Rijk en titels',
      text:
          'Je rijk is de lengte van alle straten die van jou zijn. Wie het '
          'grootste rijk heeft, krijgt een titel: Baron van een deelgemeente, '
          'Burgemeester van een gemeente, Gouverneur van een provincie en '
          'Koning van België.',
    ),
    HelpTopic(
      icon: Icons.water_drop_outlined,
      title: 'Weerbonus',
      text:
          'Wandel je in de regen of bij vrieskou (onder 0 °C), dan tellen je '
          'punten 1,5 keer. Bovenaan de kaart zie je of er nu een bonus is.',
    ),
    HelpTopic(
      icon: Icons.auto_awesome_outlined,
      title: 'Gouden en jarige straten',
      text:
          'Elke dag zijn enkele straten goud: punten ×3. Een straat die naar '
          'een persoon of gebeurtenis genoemd is, is op die datum jarig: ×3, '
          'bij een rond jubileum ×5. Je herkent ze aan de gouden rand en de '
          'taart op de kaart.',
    ),
    HelpTopic(
      icon: Icons.redeem,
      title: 'Schatkist',
      text:
          'Elke dag ligt er voor jou een schatkist in een straat waar je nog '
          'niet wandelde: +50 punten als je erlangs komt, tot middernacht.',
    ),
    HelpTopic(
      icon: Icons.shield_outlined,
      title: 'Actief blijven en schild',
      text:
          'Wie een dag minder dan 500 meter wandelt, verliest \'s nachts 1% van '
          'zijn punten. Na 7 actieve dagen op rij krijg je een schild dat '
          'één dag opvangt.',
    ),
    HelpTopic(
      icon: Icons.groups_outlined,
      title: 'Samen wandelen',
      text:
          'Start een groepswandeling en deel de code of QR-code. Wandelen '
          'jullie 15 minuten samen (binnen 40 meter), dan krijgt iedereen '
          'een bonus: ×1,2 met 2, ×1,35 met 3 en ×1,5 met 4 of meer.',
    ),
    HelpTopic(
      icon: Icons.verified_user_outlined,
      title: 'Eerlijk spel en privacy',
      text:
          'Punten met een slechte GPS, sneller dan 12 km/u of met grote '
          'sprongen tellen niet. Met een privacyzone (Profiel) tellen je '
          'meters rond je huis wel mee, maar je spoor wordt daar niet '
          'getoond.',
    ),
  ];
}
