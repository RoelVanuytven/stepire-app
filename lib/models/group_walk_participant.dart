/// Iemand die meedoet aan een groepswandeling.
class GroupWalkParticipant {
  const GroupWalkParticipant({
    required this.playerName,
    required this.color,
    required this.isPresent,
  });

  /// Leest één deelnemer.
  factory GroupWalkParticipant.fromJson(Map<String, dynamic> json) {
    return GroupWalkParticipant(
      playerName: json['playerName'] as String? ?? '',
      color: json['color'] as String? ?? '#8FA58C',
      isPresent: json['present'] as bool? ?? false,
    );
  }

  /// Spelersnaam.
  final String playerName;

  /// Kleur als #RRGGBB.
  final String color;

  /// Al 15 minuten samen gewandeld met iemand anders.
  final bool isPresent;
}
