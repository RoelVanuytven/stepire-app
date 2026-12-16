import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/street_label.dart';

void main() {
  const Size viewport = Size(400, 400);
  // Elke naam is 10 punten breed per letter en 12 hoog.
  Size measure(String name) => Size(name.length * 10.0, 12);

  List<StreetLabel> place(List<({String name, List<Offset> line})> streets) =>
      StreetLabel.place(streets: streets, measure: measure, viewport: viewport);

  group('StreetLabel.place', () {
    test('een lange horizontale straat: naam in het midden, recht', () {
      final List<StreetLabel> labels = place([
        (name: 'Kerkstraat', line: const [Offset(50, 100), Offset(350, 100)]),
      ]);

      expect(labels, hasLength(1));
      expect(labels.single.center.dx, closeTo(200, 0.001));
      expect(labels.single.center.dy, closeTo(100, 0.001));
      expect(labels.single.angle, closeTo(0, 0.001));
    });

    test('van rechts naar links getekend: toch niet ondersteboven', () {
      final StreetLabel label = place([
        (name: 'Molenweg', line: const [Offset(350, 100), Offset(50, 100)]),
      ]).single;

      expect(label.angle.abs(), lessThan(0.001));
    });

    test('schuin naar boven: de hoek volgt de straat', () {
      final StreetLabel label = place([
        (name: 'Dorp', line: const [Offset(100, 300), Offset(300, 100)]),
      ]).single;

      expect(label.angle, closeTo(-math.pi / 4, 0.001));
    });

    test('te korte straat voor haar naam: geen naam', () {
      expect(
        place([
          (
            name: 'Pieter Coutereelstraat',
            line: const [Offset(100, 100), Offset(200, 100)],
          ),
        ]),
        isEmpty,
      );
    });

    test('twee namen op dezelfde plaats: enkel de langste straat', () {
      final List<StreetLabel> labels = place([
        (name: 'Kort', line: const [Offset(150, 100), Offset(250, 100)]),
        (name: 'Langeweg', line: const [Offset(20, 102), Offset(380, 102)]),
      ]);

      expect(labels.map((label) => label.text), ['Langeweg']);
    });

    test('het midden buiten het scherm: geen naam', () {
      expect(
        place([
          (name: 'Ver', line: const [Offset(500, 100), Offset(900, 100)]),
        ]),
        isEmpty,
      );
    });

    test('een bochtige straat: de naam staat op het midden van de weg', () {
      final StreetLabel label = place([
        (
          name: 'Bocht',
          line: const [Offset(100, 100), Offset(200, 100), Offset(200, 200)],
        ),
      ]).single;

      // Het midden van 200 punten weg ligt op de hoek (200, 100).
      expect((label.center - const Offset(200, 100)).distance, lessThan(30));
    });

    test(
      'een lange straat die het scherm kruist: naam op het zichtbare stuk',
      () {
        final StreetLabel label = place([
          (
            name: 'Grote Steenweg',
            line: const [Offset(-1000, 200), Offset(1400, 200)],
          ),
        ]).single;

        expect(label.center.dx, closeTo(200, 0.001));
        expect(label.center.dy, closeTo(200, 0.001));
      },
    );

    test(
      'een straat die het scherm uit en weer in loopt: het langste stuk',
      () {
        final StreetLabel label = place([
          (
            name: 'Lus',
            line: const [
              Offset(50, 50),
              Offset(120, 50),
              Offset(120, -300),
              Offset(380, -300),
              Offset(380, 300),
              Offset(60, 300),
            ],
          ),
        ]).single;

        // Het stuk vanaf de bovenrand tot onderaan rechts is het langst.
        expect(label.center.dy, greaterThan(50));
      },
    );
  });
}
