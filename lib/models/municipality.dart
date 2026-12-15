import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/district.dart';

/// Een gemeente van het speelgebied, zoals `GET /map/municipalities` ze
/// teruggeeft.
class Municipality {
  const Municipality({
    required this.municipalityId,
    required this.name,
    required this.center,
    this.districts = const [],
    this.totalLengthMeters = 0,
    this.provinceId,
  });

  /// API -> app: maakt een [Municipality] uit JSON. Het midden komt binnen
  /// als `[lon, lat]`.
  factory Municipality.fromJson(Map<String, dynamic> json) {
    final List<dynamic> center = json['center'] as List<dynamic>;
    final List<dynamic> districts =
        json['districts'] as List<dynamic>? ?? const [];
    return Municipality(
      municipalityId: json['municipalityId'] as String,
      name: json['name'] as String,
      center: LatLng(
        (center[1] as num).toDouble(),
        (center[0] as num).toDouble(),
      ),
      totalLengthMeters: (json['totalLengthMeters'] as num?)?.toInt() ?? 0,
      provinceId: json['provinceId'] as String?,
      districts: districts
          .map((item) => District.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Vaste sleutel, bv. `balen`.
  final String municipalityId;

  /// Naam van de gemeente.
  final String name;

  /// Midden van de gemeente; de kaart kan ernaartoe springen.
  final LatLng center;

  /// De deelgemeenten, op naam.
  final List<District> districts;

  /// Samen hoeveel meter straat de gemeente telt (0 als onbekend).
  final int totalLengthMeters;

  /// Provincie (bv. antwerpen), of null bij een oudere server.
  final String? provinceId;
}
