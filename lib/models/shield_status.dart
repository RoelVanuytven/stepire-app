/// Schild en actieve dagen van een speler. Een actieve dag = minstens 500 m
/// in de straten van het spel. Na 7 actieve dagen op rij krijg je een schild;
/// het beschermt je één inactieve dag tegen de 1%-regel.
class ShieldStatus {
  const ShieldStatus({
    required this.active,
    required this.activeStreakDays,
    required this.daysToShield,
  });

  /// Leest `shield` uit het profiel.
  factory ShieldStatus.fromJson(Map<String, dynamic> json) {
    return ShieldStatus(
      active: json['active'] as bool? ?? false,
      activeStreakDays: (json['activeStreakDays'] as num?)?.toInt() ?? 0,
      daysToShield: (json['daysToShield'] as num?)?.toInt() ?? 0,
    );
  }

  /// Je hebt nu een schild.
  final bool active;

  /// Actieve dagen op rij tot gisteren.
  final int activeStreakDays;

  /// Nog zoveel actieve dagen tot een schild (0 als je er een hebt).
  final int daysToShield;

  /// Om mee te bewaren op het toestel.
  Map<String, dynamic> toJson() => {
    'active': active,
    'activeStreakDays': activeStreakDays,
    'daysToShield': daysToShield,
  };
}
