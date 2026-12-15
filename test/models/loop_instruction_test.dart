import 'package:flutter_test/flutter_test.dart';
import 'package:stepire_app/models/loop_instruction.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/turn_type.dart';

void main() {
  test('LoopInstruction leest de API (point is [lon, lat])', () {
    final LoopInstruction step = LoopInstruction.fromJson({
      'atMeters': 340,
      'turn': 'SLIGHT_LEFT',
      'streetName': 'Kapelstraat',
      'point': [5.16, 51.17],
    });

    expect(step.atMeters, 340);
    expect(step.turn, TurnType.slightLeft);
    expect(step.turn.spoken, 'schuin links');
    expect(step.streetName, 'Kapelstraat');
    expect(step.point.latitude, 51.17);
    expect(step.point.longitude, 5.16);
  });

  test('onbekende soort wordt rechtdoor', () {
    expect(TurnType.fromApi('ZIGZAG'), TurnType.straight);
    expect(TurnType.fromApi('U_TURN'), TurnType.uTurn);
  });

  test('PlannedLoop leest de instructies, en zonder blijft de lijst leeg', () {
    final Map<String, dynamic> json = {
      'loopId': 1,
      'lengthMeters': 800,
      'expectedPoints': 160,
      'newStreets': 4,
      'conquerableStreets': 4,
      'streetNames': ['Astraat'],
      'line': [
        [5.16, 51.17],
        [5.16, 51.18],
      ],
    };

    expect(PlannedLoop.fromJson(json).instructions, isEmpty);

    json['instructions'] = [
      {
        'atMeters': 0,
        'turn': 'START',
        'streetName': 'Astraat',
        'point': [5.16, 51.17],
      },
      {
        'atMeters': 800,
        'turn': 'FINISH',
        'streetName': '',
        'point': [5.16, 51.17],
      },
    ];
    final PlannedLoop loop = PlannedLoop.fromJson(json);

    expect(loop.instructions, hasLength(2));
    expect(loop.instructions.last.turn, TurnType.finish);
  });
}
