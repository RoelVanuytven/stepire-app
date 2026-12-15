/// Een lid van een groep.
class GroupMember {
  const GroupMember({
    required this.playerName,
    required this.color,
    required this.isOwner,
  });

  /// API -> app.
  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      playerName: json['playerName'] as String,
      color: json['color'] as String? ?? '',
      isOwner: json['isOwner'] as bool? ?? false,
    );
  }

  /// Naam van de speler.
  final String playerName;

  /// Kleur van de speler als `#RRGGBB`.
  final String color;

  /// `true` voor de eigenaar van de groep.
  final bool isOwner;
}
