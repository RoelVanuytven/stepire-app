import 'package:flutter/material.dart';

/// Belletje met het aantal ongelezen meldingen.
class NotificationBellWidget extends StatelessWidget {
  const NotificationBellWidget({
    super.key,
    required this.unreadCount,
    required this.onPressed,
  });

  /// Aantal ongelezen meldingen.
  final int unreadCount;

  /// Opent de meldingen.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: unreadCount == 0
          ? 'Meldingen'
          : 'Meldingen, $unreadCount ongelezen',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: unreadCount > 0,
        label: Text(unreadCount > 9 ? '9+' : '$unreadCount'),
        child: Icon(
          unreadCount > 0 ? Icons.notifications : Icons.notifications_none,
        ),
      ),
    );
  }
}
