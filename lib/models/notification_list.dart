import 'package:stepire_app/models/app_notification.dart';

/// Je meldingen (nieuwste eerst) en hoeveel er nog ongelezen zijn.
class NotificationList {
  const NotificationList({required this.unreadCount, required this.items});

  /// Leest het antwoord van `GET /notifications`.
  factory NotificationList.fromJson(Map<String, dynamic> json) {
    final List<dynamic> items = json['items'] as List<dynamic>? ?? const [];
    return NotificationList(
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      items: items
          .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Geen meldingen.
  static const NotificationList empty = NotificationList(
    unreadCount: 0,
    items: [],
  );

  /// Aantal ongelezen.
  final int unreadCount;

  /// Hoogstens 50 meldingen.
  final List<AppNotification> items;
}
