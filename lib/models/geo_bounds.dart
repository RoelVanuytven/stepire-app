/// Een rechthoek op de kaart, om straten in een gebied op te vragen.
class GeoBounds {
  const GeoBounds({
    required this.minLon,
    required this.minLat,
    required this.maxLon,
    required this.maxLat,
  });

  /// Westelijke rand.
  final double minLon;

  /// Zuidelijke rand.
  final double minLat;

  /// Oostelijke rand.
  final double maxLon;

  /// Noordelijke rand.
  final double maxLat;

  /// De rechthoek zoals de backend ze verwacht in `?bbox=`:
  /// `minLon,minLat,maxLon,maxLat`, met vijf cijfers na de komma.
  String toQuery() {
    return [
      minLon,
      minLat,
      maxLon,
      maxLat,
    ].map((value) => value.toStringAsFixed(5)).join(',');
  }

  /// Ligt het punt ([lat], [lon]) binnen de rechthoek?
  bool contains(double lat, double lon) {
    return lon >= minLon && lon <= maxLon && lat >= minLat && lat <= maxLat;
  }
}
