import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/points_breakdown.dart';
import 'package:stepire_app/models/walk_street.dart';
import 'package:stepire_app/models/weather_bonus.dart';

/// Een eigen wandeling, zoals `/walks` ze teruggeeft.
class Walk {
  const Walk({
    required this.walkId,
    required this.name,
    required this.startedAt,
    required this.endedAt,
    required this.isPending,
    required this.distanceMeters,
    required this.points,
    this.note,
    this.weatherBonus = WeatherBonus.none,
    this.streets = const [],
    this.track = const [],
    this.breakdown,
    this.groupSize,
    this.isQueued = false,
  });

  /// Een wandeling die zonder netwerk in de wachtrij op de gsm staat.
  factory Walk.queued({
    required DateTime startedAt,
    required DateTime endedAt,
    required int distanceMeters,
    String? name,
  }) {
    return Walk(
      walkId: 'wachtrij-${startedAt.toUtc().toIso8601String()}',
      name: name == null || name.trim().isEmpty ? 'Wandeling (wachtrij)' : name,
      startedAt: startedAt,
      endedAt: endedAt,
      isPending: true,
      isQueued: true,
      distanceMeters: distanceMeters,
      points: 0,
    );
  }

  /// API -> app. Het spoor komt binnen als `[lon, lat]`-punten en is leeg in
  /// de lijst (enkel bij één wandeling).
  factory Walk.fromJson(Map<String, dynamic> json) {
    final List<dynamic> streets = json['streets'] as List<dynamic>? ?? const [];
    final List<dynamic> track = json['track'] as List<dynamic>? ?? const [];
    return Walk(
      walkId: json['walkId'] as String,
      name: json['name'] as String,
      note: json['note'] as String?,
      startedAt: DateTime.parse(json['startedAt'] as String).toLocal(),
      endedAt: DateTime.parse(json['endedAt'] as String).toLocal(),
      isPending: json['status'] == 'PENDING',
      distanceMeters: (json['distanceMeters'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      weatherBonus: WeatherBonus.fromApi(json['weatherBonus'] as String?),
      breakdown: json['breakdown'] == null
          ? null
          : PointsBreakdown.fromJson(json['breakdown'] as Map<String, dynamic>),
      groupSize: (json['groupSize'] as num?)?.toInt(),
      streets: streets
          .map((item) => WalkStreet.fromJson(item as Map<String, dynamic>))
          .toList(),
      track: track.map((item) {
        final List<dynamic> pair = item as List<dynamic>;
        return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
      }).toList(),
    );
  }

  /// Vaste sleutel.
  final String walkId;

  /// Naam (door de speler aan te passen).
  final String name;

  /// Notitie van de speler, of `null`.
  final String? note;

  /// Begin (lokale tijd).
  final DateTime startedAt;

  /// Einde (lokale tijd).
  final DateTime endedAt;

  /// `true` zolang de server de punten nog berekent.
  final bool isPending;

  /// Afstand die meetelt, in meter.
  final int distanceMeters;

  /// Totaal aantal punten.
  final int points;

  /// Regen of vrieskou tijdens de wandeling (x1,5), of geen bonus.
  final WeatherBonus weatherBonus;

  /// De straten met punten, meeste punten eerst.
  final List<WalkStreet> streets;

  /// Het spoor (leeg in de lijst).
  final List<LatLng> track;

  /// Hoe de punten zijn opgebouwd, of null (nog niet berekend of ouder).
  final PointsBreakdown? breakdown;

  /// Aantal aanwezigen bij een groepswandeling (jij meegeteld), of null.
  final int? groupSize;

  /// Zonder netwerk bewaard: staat nog in de wachtrij op de gsm.
  final bool isQueued;

  /// Hoe lang de wandeling duurde.
  Duration get duration => endedAt.difference(startedAt);

  /// Hoeveel straten deze wandeling veroverde.
  int get conqueredCount => streets.where((street) => street.conquered).length;
}
