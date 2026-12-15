import 'package:stepire_app/models/group_member.dart';

/// Een groep spelers die samen wandelen, zoals `/groups` ze teruggeeft.
class Group {
  const Group({
    required this.groupId,
    required this.name,
    required this.ownerName,
    required this.memberCount,
    required this.isMember,
    required this.isOwner,
    this.description,
    this.createdAt,
    this.members = const [],
  });

  /// API -> app. De leden komen enkel mee bij één groep, niet in de lijst.
  factory Group.fromJson(Map<String, dynamic> json) {
    final List<dynamic> members = json['members'] as List<dynamic>? ?? const [];
    final String? createdAt = json['createdAt'] as String?;
    return Group(
      groupId: json['groupId'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      ownerName: json['ownerName'] as String? ?? '',
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
      isMember: json['isMember'] as bool? ?? false,
      isOwner: json['isOwner'] as bool? ?? false,
      createdAt: createdAt == null ? null : DateTime.parse(createdAt).toLocal(),
      members: members
          .map((item) => GroupMember.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Vaste sleutel.
  final String groupId;

  /// Naam van de groep.
  final String name;

  /// Uitleg, of `null`.
  final String? description;

  /// Naam van de eigenaar.
  final String ownerName;

  /// Aantal leden (de eigenaar telt mee).
  final int memberCount;

  /// `true` als de ingelogde speler lid is.
  final bool isMember;

  /// `true` als de ingelogde speler de eigenaar is.
  final bool isOwner;

  /// Wanneer de groep aangemaakt werd (lokale tijd), of `null`.
  final DateTime? createdAt;

  /// De leden, eigenaar eerst (leeg in de lijst).
  final List<GroupMember> members;
}
