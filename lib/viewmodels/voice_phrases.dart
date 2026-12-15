import 'package:stepire_app/models/loop_instruction.dart';
import 'package:stepire_app/models/turn_type.dart';

/// Alle zinnen van de gesproken route op één plaats, zodat ze makkelijk te
/// lezen, te testen en aan te passen zijn. Kort, want je hoort ze onderweg.
class VoicePhrases {
  const VoicePhrases._();

  /// Afstand zoals je ze zegt: "80 meter" of "4,1 kilometer".
  static String distance(num meters) {
    if (meters < 1000) return '${(meters / 10).round() * 10} meter';
    final String km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '${km.endsWith(',0') ? km.substring(0, km.length - 2) : km} kilometer';
  }

  /// Bij de start van een lus.
  static String loopStarted(int lengthMeters, String firstStreet) {
    final String via = firstStreet.isEmpty
        ? ''
        : ' Vertrek via de $firstStreet.';
    return 'Lus van ${distance(lengthMeters)} gestart.$via';
  }

  /// Bij de start zonder lus.
  static const String started = 'Opname gestart.';

  /// Bij pauze.
  static const String paused = 'Opname gepauzeerd.';

  /// Na een pauze.
  static const String resumed = 'We gaan verder.';

  /// Als je de spraak aanzet.
  static const String voiceOn = 'Spraak staat aan.';

  /// Een afslag die eraan komt: "Over 50 meter linksaf: Kerkstraat."
  static String ahead(LoopInstruction step, num meters) =>
      'Over ${distance(meters)} ${step.turn.spoken}${_street(step, ': ')}.';

  /// Een afslag die nu komt: "Nu linksaf, Kerkstraat."
  static String now(LoopInstruction step) =>
      'Nu ${step.turn.spoken}${_street(step, ', ')}.';

  /// Terug aan het vertrekpunt.
  static const String finished =
      'Je bent terug aan je vertrekpunt. Druk op Stoppen om je wandeling te '
      'bewaren.';

  /// Van de lus af.
  static String offRoute(String street) => street.isEmpty
      ? 'Je bent van de lus af. Keer terug naar de lijn.'
      : 'Je bent van de lus af. Keer terug naar de $street.';

  /// Weer op de lus.
  static const String backOnRoute = 'Je bent terug op de lus.';

  /// Elke volle kilometer: "2 kilometer gewandeld, ongeveer 240 punten."
  static String kilometer(int km, int? points) {
    final String score = points == null ? '' : ', ongeveer $points punten';
    return '$km kilometer gewandeld$score.';
  }

  /// Een straat voor 90% gewandeld: +25% punten.
  static String streetAlmostDone(String street) =>
      '$street voor 90 procent gewandeld: 25 procent extra.';

  /// Balk vóór de start: "Vertrek via de Kerkstraat".
  static String departBanner(String street) =>
      street.isEmpty ? 'Volg de lijn op de kaart' : 'Vertrek via de $street';

  /// Balk als je van de lus af bent.
  static String offRouteBanner(String street) => street.isEmpty
      ? 'Van de lus af · keer terug naar de lijn'
      : 'Van de lus af · keer terug naar de $street';

  /// Tekst voor de balk op het scherm: "Over 60 m linksaf · Kerkstraat".
  static String banner(LoopInstruction step, num meters) {
    final String street = step.streetName.isEmpty
        ? ''
        : ' · ${step.streetName}';
    if (step.turn == TurnType.finish) {
      return 'Nog ${(meters / 10).round() * 10} m tot je vertrekpunt';
    }
    return 'Over ${(meters / 10).round() * 10} m ${step.turn.spoken}$street';
  }

  static String _street(LoopInstruction step, String separator) =>
      step.streetName.isEmpty ? '' : '$separator${step.streetName}';
}
