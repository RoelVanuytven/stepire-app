import 'package:stepire_app/models/map_tile.dart';
import 'package:stepire_app/models/street.dart';

/// De straten van één vak, zoals de server ze gaf, met het moment waarop.
///
/// De app bewaart vakken in een geheugen (`StreetTileCacheService`) zodat de kaart,
/// een wandeling en het opnemen dezelfde straten meteen kunnen tonen, zonder
/// ze opnieuw te downloaden. [json] is het antwoord van de server, zodat het
/// vak ook op de gsm bewaard kan worden ([toStored]).
class StreetTile {
  const StreetTile({
    required this.tile,
    required this.streets,
    required this.json,
    required this.fetchedAt,
  });

  /// Maakt een vak uit het antwoord van `/map/streets` ([json]).
  factory StreetTile.fromServer(
    MapTile tile,
    List<dynamic> json,
    DateTime fetchedAt,
  ) {
    return StreetTile(
      tile: tile,
      streets: json
          .map((item) => Street.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      json: json,
      fetchedAt: fetchedAt,
    );
  }

  /// Leest een vak dat op de gsm bewaard was ([toStored]), of null als het
  /// bestand niet klopt.
  static StreetTile? fromStored(MapTile tile, Object? stored) {
    if (stored is! Map<String, dynamic>) return null;
    final Object? json = stored['streets'];
    final DateTime? fetchedAt = DateTime.tryParse(
      stored['fetchedAt'] as String? ?? '',
    );
    if (json is! List<dynamic> || fetchedAt == null) return null;
    return StreetTile.fromServer(tile, json, fetchedAt);
  }

  /// Om op de gsm te bewaren: het antwoord van de server en het tijdstip.
  Map<String, dynamic> toStored() => {
    'fetchedAt': fetchedAt.toIso8601String(),
    'streets': json,
  };

  /// Het vak.
  final MapTile tile;

  /// De straten die het vak raken.
  final List<Street> streets;

  /// Het antwoord van de server, ongewijzigd.
  final List<dynamic> json;

  /// Wanneer de server dit antwoord gaf.
  final DateTime fetchedAt;
}
