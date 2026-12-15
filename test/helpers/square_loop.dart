import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/loop_instruction.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/turn_type.dart';

/// Een verzonnen vierkante lus van 4 x 200 m voor tests van de gesproken
/// route: noord (Astraat), oost (Bstraat), zuid (Cstraat), west (Dstraat),
/// telkens rechtsaf. Een punt om de 10 m.
class SquareLoop {
  const SquareLoop._();

  /// Breedtegraad van het vertrekpunt.
  static const double lat = 51.17;

  /// Lengtegraad van het vertrekpunt.
  static const double lon = 5.16;

  static const double _meterLat = 1 / 111320;
  static const double _meterLon = 1 / (111320 * 0.6271);

  /// Een punt op [x] meter oost en [y] meter noord van het vertrek.
  static LatLng at(double x, double y) =>
      LatLng(lat + y * _meterLat, lon + x * _meterLon);

  /// De lijn van de lus (eerste = laatste punt).
  static List<LatLng> line() {
    final List<LatLng> points = [];
    for (int i = 0; i < 20; i++) {
      points.add(at(0, i * 10.0));
    }
    for (int i = 0; i < 20; i++) {
      points.add(at(i * 10.0, 200));
    }
    for (int i = 0; i < 20; i++) {
      points.add(at(200, 200 - i * 10.0));
    }
    for (int i = 0; i <= 20; i++) {
      points.add(at(200 - i * 10.0, 0));
    }
    return points;
  }

  /// Hoe je langs de lus wandelt: een plaats om de [step] meter.
  static List<LatLng> walk({double step = 5}) {
    final List<LatLng> points = [];
    for (double d = 0; d <= 800; d += step) {
      if (d <= 200) {
        points.add(at(0, d));
      } else if (d <= 400) {
        points.add(at(d - 200, 200));
      } else if (d <= 600) {
        points.add(at(200, 600 - d));
      } else {
        points.add(at(800 - d, 0));
      }
    }
    return points;
  }

  /// De instructies zoals de server ze geeft.
  static List<LoopInstruction> instructions() => [
    LoopInstruction(
      atMeters: 0,
      turn: TurnType.start,
      streetName: 'Astraat',
      point: at(0, 0),
    ),
    LoopInstruction(
      atMeters: 200,
      turn: TurnType.right,
      streetName: 'Bstraat',
      point: at(0, 200),
    ),
    LoopInstruction(
      atMeters: 400,
      turn: TurnType.right,
      streetName: 'Cstraat',
      point: at(200, 200),
    ),
    LoopInstruction(
      atMeters: 600,
      turn: TurnType.right,
      streetName: 'Dstraat',
      point: at(200, 0),
    ),
    LoopInstruction(
      atMeters: 800,
      turn: TurnType.finish,
      streetName: '',
      point: at(0, 0),
    ),
  ];

  /// De hele lus als [PlannedLoop].
  static PlannedLoop loop() => PlannedLoop(
    loopId: 1,
    lengthMeters: 800,
    expectedPoints: 160,
    newStreets: 4,
    conquerableStreets: 4,
    streetNames: const ['Astraat', 'Bstraat', 'Cstraat', 'Dstraat'],
    line: line(),
    instructions: instructions(),
  );
}
