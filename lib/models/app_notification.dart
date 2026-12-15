import 'package:stepire_app/models/notification_type.dart';

/// Eén melding, zoals `GET /notifications` ze stuurt.
class AppNotification {
  const AppNotification({
    required this.notificationId,
    required this.type,
    required this.text,
    required this.createdAt,
    required this.isRead,
    this.streetId,
    this.streetName,
    this.otherPlayerName,
    this.points,
  });

  /// Leest één melding.
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      notificationId: (json['notificationId'] as num).toInt(),
      type: NotificationType.fromApi(json['type'] as String?),
      text: json['text'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      isRead: json['read'] as bool? ?? false,
      streetId: json['streetId'] as String?,
      streetName: json['streetName'] as String?,
      otherPlayerName: json['otherPlayerName'] as String?,
      points: (json['points'] as num?)?.toInt(),
    );
  }

  /// Id van de melding.
  final int notificationId;

  /// Soort melding.
  final NotificationType type;

  /// Tekst om te tonen.
  final String text;

  /// Wanneer.
  final DateTime createdAt;

  /// Al gelezen.
  final bool isRead;

  /// De straat, of null.
  final String? streetId;

  /// Naam van de straat, of null.
  final String? streetName;

  /// De andere speler, of null.
  final String? otherPlayerName;

  /// Punten erbij of eraf, of null.
  final int? points;
}
