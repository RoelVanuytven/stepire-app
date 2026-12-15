import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/turn_type.dart';

/// Eén instructie van een lus, zodat de app de route kan voorlezen: na
/// [atMeters] meter van de lus doe je [turn] en loop je [streetName] in.
class LoopInstruction {
  const LoopInstruction({
    required this.atMeters,
    required this.turn,
    required this.streetName,
    required this.point,
  });

  /// Leest één instructie van `GET /map/loops` (`point` is `[lon, lat]`).
  factory LoopInstruction.fromJson(Map<String, dynamic> json) {
    final List<dynamic> point = json['point'] as List<dynamic>? ?? const [0, 0];
    return LoopInstruction(
      atMeters: (json['atMeters'] as num?)?.toInt() ?? 0,
      turn: TurnType.fromApi(json['turn'] as String?),
      streetName: json['streetName'] as String? ?? '',
      point: LatLng((point[1] as num).toDouble(), (point[0] as num).toDouble()),
    );
  }

  /// Na hoeveel meter van de lus (0 = start).
  final int atMeters;

  /// Wat je daar doet.
  final TurnType turn;

  /// De straat waar je daarna in loopt (leeg bij het einde).
  final String streetName;

  /// Waar.
  final LatLng point;
}
