import 'package:stepire_app/models/group_walk_participant.dart';

/// Een groepswandeling: samen wandelen voor de groepsbonus. Anderen doen mee
/// met de [code] of door de QR-code ([joinLink]) te scannen.
class GroupWalk {
  const GroupWalk({
    required this.groupWalkId,
    required this.groupId,
    required this.groupName,
    required this.code,
    required this.joinLink,
    required this.startedAt,
    required this.isHost,
    required this.participants,
    this.endedAt,
  });

  /// Leest het antwoord van de server.
  factory GroupWalk.fromJson(Map<String, dynamic> json) {
    final List<dynamic> participants =
        json['participants'] as List<dynamic>? ?? const [];
    final String? endedAt = json['endedAt'] as String?;
    return GroupWalk(
      groupWalkId: json['groupWalkId'] as String,
      groupId: json['groupId'] as String,
      groupName: json['groupName'] as String? ?? '',
      code: json['code'] as String,
      joinLink: json['joinLink'] as String? ?? '',
      startedAt: DateTime.parse(json['startedAt'] as String).toLocal(),
      endedAt: endedAt == null ? null : DateTime.parse(endedAt).toLocal(),
      isHost: json['isHost'] as bool? ?? false,
      participants: participants
          .map(
            (item) =>
                GroupWalkParticipant.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  /// Sleutel van de groepswandeling.
  final String groupWalkId;

  /// De groep.
  final String groupId;

  /// Naam van de groep.
  final String groupName;

  /// Code van 6 tekens om mee te wandelen.
  final String code;

  /// Inhoud van de QR-code.
  final String joinLink;

  /// Begin.
  final DateTime startedAt;

  /// Einde, of null zolang ze loopt.
  final DateTime? endedAt;

  /// Jij startte ze.
  final bool isHost;

  /// Wie meedoet.
  final List<GroupWalkParticipant> participants;

  /// Loopt de groepswandeling nog?
  bool get isOpen => endedAt == null;

  /// Hoeveel deelnemers al aanwezig zijn.
  int get presentCount => participants.where((p) => p.isPresent).length;
}
