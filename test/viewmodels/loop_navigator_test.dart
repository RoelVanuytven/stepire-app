import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/turn_type.dart';
import 'package:stepire_app/viewmodels/loop_navigator.dart';
import 'package:stepire_app/viewmodels/voice_phrases.dart';

import '../helpers/square_loop.dart';

void main() {
  LoopNavigator navigator() => LoopNavigator(
    line: SquareLoop.line(),
    instructions: SquareLoop.instructions(),
  );

  test('zegt elke afslag twee keer (vooraf en nu) en het einde', () {
    final LoopNavigator nav = navigator();
    final List<String> said = [
      for (final LatLng here in SquareLoop.walk()) ...nav.onPosition(here),
    ];

    expect(said, [
      'Over 60 meter rechtsaf: Bstraat.',
      'Nu rechtsaf, Bstraat.',
      'Over 60 meter rechtsaf: Cstraat.',
      'Nu rechtsaf, Cstraat.',
      'Over 60 meter rechtsaf: Dstraat.',
      'Nu rechtsaf, Dstraat.',
      VoicePhrases.finished,
    ]);
    expect(nav.offRoute, isFalse);
  });

  test('volgt de afstand tot de volgende afslag', () {
    final LoopNavigator nav = navigator();
    nav.onPosition(SquareLoop.at(0, 50));

    expect(nav.upcoming!.turn, TurnType.right);
    expect(nav.upcoming!.streetName, 'Bstraat');
    expect(nav.metersToUpcoming, closeTo(150, 2));
    expect(nav.currentStreet, 'Astraat');
  });

  test('van de lus af na twee plaatsen, en terug op de lus', () {
    final LoopNavigator nav = navigator();
    nav.onPosition(SquareLoop.at(0, 100));

    expect(nav.onPosition(SquareLoop.at(60, 100)), isEmpty);
    expect(nav.onPosition(SquareLoop.at(65, 100)), [
      'Je bent van de lus af. Keer terug naar de Astraat.',
    ]);
    expect(nav.offRoute, isTrue);
    expect(nav.onPosition(SquareLoop.at(30, 100)), isEmpty);
    expect(nav.onPosition(SquareLoop.at(5, 110)), [VoicePhrases.backOnRoute]);
    expect(nav.offRoute, isFalse);
  });

  test('aan het vertrekpunt zelf is de lus nog niet gedaan', () {
    final LoopNavigator nav = navigator();

    expect(nav.onPosition(SquareLoop.at(0, 0)), isEmpty);
    expect(nav.onPosition(SquareLoop.at(0, 5)), isEmpty);
  });

  test('VoicePhrases zegt afstanden zoals een mens', () {
    expect(VoicePhrases.distance(57), '60 meter');
    expect(VoicePhrases.distance(4120), '4,1 kilometer');
    expect(VoicePhrases.distance(3000), '3 kilometer');
    expect(
      VoicePhrases.kilometer(2, 240),
      '2 kilometer gewandeld, ongeveer 240 punten.',
    );
    expect(VoicePhrases.kilometer(1, null), '1 kilometer gewandeld.');
  });
}
