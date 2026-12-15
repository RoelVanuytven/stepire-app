import 'package:stepire_app/models/gps_point.dart';

/// Een wandeling die zonder netwerk bewaard werd en nog naar de server moet.
class QueuedWalk {
  const QueuedWalk({
    required this.queueId,
    required this.startedAt,
    required this.endedAt,
    required this.points,
    this.name,
    this.groupWalkId,
  });

  /// Leest een wandeling uit de wachtrij op de gsm.
  factory QueuedWalk.fromJson(Map<String, dynamic> json) {
    final List<dynamic> points = json['points'] as List<dynamic>? ?? const [];
    return QueuedWalk(
      queueId: json['queueId'] as String,
      name: json['name'] as String?,
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: DateTime.parse(json['endedAt'] as String),
      groupWalkId: json['groupWalkId'] as String?,
      points: points
          .map((point) => GpsPoint.fromJson(point as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Eigen sleutel in de wachtrij.
  final String queueId;

  /// Naam, of null.
  final String? name;

  /// Begin.
  final DateTime startedAt;

  /// Einde.
  final DateTime endedAt;

  /// De GPS-punten.
  final List<GpsPoint> points;

  /// Groepswandeling, of null.
  final String? groupWalkId;

  /// Om te bewaren.
  Map<String, dynamic> toJson() => {
    'queueId': queueId,
    'name': ?name,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': endedAt.toUtc().toIso8601String(),
    'groupWalkId': ?groupWalkId,
    'points': points.map((point) => point.toJson()).toList(),
  };
}
