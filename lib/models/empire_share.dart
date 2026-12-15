/// Jouw deel van één gemeente: hoeveel meter straat je er bezit tegenover
/// alle straten van de gemeente.
class EmpireShare {
  const EmpireShare({
    required this.name,
    required this.empireMeters,
    required this.totalLengthMeters,
  });

  /// Naam van de gemeente, bv. Balen.
  final String name;

  /// Meter straat die jij er bezit.
  final int empireMeters;

  /// Alle straten van de gemeente samen, in meter.
  final int totalLengthMeters;

  /// Jouw deel, van 0 tot 1.
  double get fraction => totalLengthMeters <= 0
      ? 0
      : (empireMeters / totalLengthMeters).clamp(0, 1).toDouble();

  /// Jouw deel als tekst: "3,4%", of "<0,1%" voor een heel klein deel. Null
  /// als de lengte van de gemeente onbekend is.
  String? get percentLabel {
    if (totalLengthMeters <= 0) return null;
    final double percent = fraction * 100;
    if (percent > 0 && percent < 0.1) return '<0,1%';
    return '${percent.toStringAsFixed(1).replaceAll('.', ',')}%';
  }
}
