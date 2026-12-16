import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/district.dart';
import 'package:stepire_app/models/geo_bounds.dart';

/// Een Belgische gemeente, zoals `GET /map/municipalities` ze teruggeeft.
///
/// Sinds 0.17.0 zijn dat alle gemeenten van België; wie nog in de wachtrij
/// staat om ingeladen te worden, heeft [loaded] `false`.
class Municipality {
  const Municipality({
    required this.municipalityId,
    required this.name,
    required this.center,
    this.districts = const [],
    this.totalLengthMeters = 0,
    this.provinceId,
    this.loaded = true,
    this.bounds,
  });

  /// API -> app: maakt een [Municipality] uit JSON. Het midden komt binnen
  /// als `[lon, lat]`.
  factory Municipality.fromJson(Map<String, dynamic> json) {
    final List<dynamic> center = json['center'] as List<dynamic>;
    final List<dynamic> districts =
        json['districts'] as List<dynamic>? ?? const [];
    final List<dynamic>? bounds = json['bounds'] as List<dynamic>?;
    return Municipality(
      municipalityId: json['municipalityId'] as String,
      name: json['name'] as String,
      center: LatLng(
        (center[1] as num).toDouble(),
        (center[0] as num).toDouble(),
      ),
      totalLengthMeters: (json['totalLengthMeters'] as num?)?.toInt() ?? 0,
      provinceId: json['provinceId'] as String?,
      // Een oudere server kent `loaded` niet: daar is elke gemeente klaar.
      loaded: json['loaded'] as bool? ?? true,
      bounds: bounds == null || bounds.length != 4
          ? null
          : GeoBounds(
              minLon: (bounds[0] as num).toDouble(),
              minLat: (bounds[1] as num).toDouble(),
              maxLon: (bounds[2] as num).toDouble(),
              maxLat: (bounds[3] as num).toDouble(),
            ),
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

  /// `true` als de straten ingeladen zijn; `false` = staat nog in de
  /// wachtrij van de server.
  final bool loaded;

  /// Kader rond de gemeente, of null als de server het niet meegaf.
  final GeoBounds? bounds;
}
