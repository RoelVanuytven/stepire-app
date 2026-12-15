import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/street_birthday.dart';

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
    this.birthday,
  });

  /// API -> app: maakt een [Street] uit JSON. De backend stuurt elk punt als
  /// `[lon, lat]`; de kaart wil `LatLng(lat, lon)`.
  factory Street.fromJson(Map<String, dynamic> json) {
    final List<dynamic> lines = json['lines'] as List<dynamic>? ?? const [];
    final Map<String, dynamic>? birthday =
        json['birthday'] as Map<String, dynamic>?;
    return Street(
      streetId: json['streetId'] as String,
      name: json['name'] as String,
      districtId: json['districtId'] as String? ?? '',
      lengthMeters: (json['lengthMeters'] as num?)?.toInt() ?? 0,
      lines: lines.map((line) => _parseLine(line as List<dynamic>)).toList(),
      ownerName: json['ownerName'] as String?,
      ownerColor: json['ownerColor'] as String?,
      isGolden: json['golden'] as bool? ?? false,
      birthday: birthday == null ? null : StreetBirthday.fromJson(birthday),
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

  /// Vandaag jarig (x3, x5 bij een rond jubileum), of null.
  final StreetBirthday? birthday;

  /// Het middelste punt van de langste lijn (voor een markering op de kaart).
  LatLng? get middle {
    if (lines.isEmpty) return null;
    final List<LatLng> longest = lines.reduce(
      (a, b) => a.length >= b.length ? a : b,
    );
    return longest.isEmpty ? null : longest[longest.length ~/ 2];
  }

  /// `true` als een speler de straat veroverd heeft.
  bool get hasOwner => ownerName != null;

  static List<LatLng> _parseLine(List<dynamic> line) {
    return line.map((point) {
      final List<dynamic> pair = point as List<dynamic>;
      return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
    }).toList();
  }
}
