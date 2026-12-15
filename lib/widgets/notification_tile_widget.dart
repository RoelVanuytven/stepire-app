import 'package:flutter/material.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/app_notification.dart';
import 'package:stepire_app/models/notification_type.dart';

/// Eén melding in de lijst: icoon per soort, tekst en tijdstip. Ongelezen
/// meldingen staan vet.
class NotificationTileWidget extends StatelessWidget {
  const NotificationTileWidget({super.key, required this.notification});

  /// De melding.
  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final (IconData icon, Color color) = switch (notification.type) {
      NotificationType.streetLost => (Icons.flag_outlined, colors.error),
      NotificationType.streetsDecayed => (Icons.trending_down, colors.error),
      NotificationType.shieldEarned => (Icons.shield, colors.secondary),
      NotificationType.shieldUsed => (Icons.shield_outlined, colors.secondary),
      NotificationType.treasureFound => (Icons.redeem, colors.secondary),
      NotificationType.jubileeTomorrow => (Icons.cake, colors.secondary),
      NotificationType.storyApproved => (Icons.menu_book, colors.primary),
      NotificationType.storyRejected => (
        Icons.menu_book_outlined,
        colors.outline,
      ),
      NotificationType.other => (Icons.notifications_none, colors.outline),
    };
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        notification.text,
        style: notification.isRead
            ? theme.textTheme.bodyLarge
            : theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(Formatters.dateTime(notification.createdAt)),
    );
  }
}
