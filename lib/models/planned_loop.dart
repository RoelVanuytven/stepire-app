import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/loop_instruction.dart';

/// Een lus van de lusplanner: een wandeling terug naar je vertrekpunt langs
/// straten die veel punten opleveren.
class PlannedLoop {
  const PlannedLoop({
    required this.loopId,
    required this.lengthMeters,
    required this.expectedPoints,
    required this.newStreets,
    required this.conquerableStreets,
    required this.streetNames,
    required this.line,
    this.instructions = const [],
  });

  /// Leest één lus van `GET /map/loops`.
  factory PlannedLoop.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    final List<dynamic> line = json['line'] as List<dynamic>? ?? const [];
    final List<dynamic> names =
        json['streetNames'] as List<dynamic>? ?? const [];
    final List<dynamic> steps =
        json['instructions'] as List<dynamic>? ?? const [];
    return PlannedLoop(
      loopId: read('loopId'),
      lengthMeters: read('lengthMeters'),
      expectedPoints: read('expectedPoints'),
      newStreets: read('newStreets'),
      conquerableStreets: read('conquerableStreets'),
      streetNames: names.map((name) => name as String).toList(),
      line: line.map((item) {
        final List<dynamic> pair = item as List<dynamic>;
        return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
      }).toList(),
      instructions: steps
          .map((step) => LoopInstruction.fromJson(step as Map<String, dynamic>))
          .toList(),
    );
  }

  /// 1 = beste.
  final int loopId;

  /// Lengte in meter.
  final int lengthMeters;

  /// Verwachte punten (zonder weer- of groepsbonus).
  final int expectedPoints;

  /// Straten waar je nog nooit kwam (x2).
  final int newStreets;

  /// Straten die nog niet van jou zijn.
  final int conquerableStreets;

  /// De straten, in volgorde.
  final List<String> streetNames;

  /// De lus; eerste = laatste punt.
  final List<LatLng> line;

  /// START, de afslagen en FINISH voor de gesproken route (leeg bij een
  /// server van vóór contract 0.16.0).
  final List<LoopInstruction> instructions;
}
