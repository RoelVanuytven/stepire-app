import 'package:latlong2/latlong.dart';

/// Een straat op de spelkaart, zoals `GET /map/streets` ze teruggeeft.
class Street {
  const Street({
    required this.streetId,
    required this.name,
    required this.districtId,
    required this.lengthMeters,
    required this.lines,
    this.ownerName,
    this.ownerColor,
    this.isGolden = false,
  });

  /// API -> app: maakt een [Street] uit JSON. De backend stuurt elk punt als
  /// `[lon, lat]`; de kaart wil `LatLng(lat, lon)`.
  factory Street.fromJson(Map<String, dynamic> json) {
    final List<dynamic> lines = json['lines'] as List<dynamic>? ?? const [];
    return Street(
      streetId: json['streetId'] as String,
      name: json['name'] as String,
      districtId: json['districtId'] as String? ?? '',
      lengthMeters: (json['lengthMeters'] as num?)?.toInt() ?? 0,
      lines: lines.map((line) => _parseLine(line as List<dynamic>)).toList(),
      ownerName: json['ownerName'] as String?,
      ownerColor: json['ownerColor'] as String?,
      isGolden: json['golden'] as bool? ?? false,
    );
  }

  /// Vaste sleutel van de straat (deelgemeente + naam).
  final String streetId;

  /// Straatnaam.
  final String name;

  /// Sleutel van de deelgemeente waarin de straat ligt.
  final String districtId;

  /// Totale lengte in meter.
  final int lengthMeters;

  /// De lijnen van de straat: een straat bestaat meestal uit meerdere stukken.
  final List<List<LatLng>> lines;

  /// Naam van de eigenaar, of `null` als de straat nog van niemand is.
  final String? ownerName;

  /// Kleur van de eigenaar als `#RRGGBB`, of `null`.
  final String? ownerColor;

  /// Vandaag een gouden straat: x3 punten.
  final bool isGolden;

  /// `true` als een speler de straat veroverd heeft.
  bool get hasOwner => ownerName != null;

  static List<LatLng> _parseLine(List<dynamic> line) {
    return line.map((point) {
      final List<dynamic> pair = point as List<dynamic>;
      return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
    }).toList();
  }
}
