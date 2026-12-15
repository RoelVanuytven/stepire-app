import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/notifications_view_model.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';
import 'package:stepire_app/widgets/notification_bell_widget.dart';
import 'package:stepire_app/widgets/weather_now_chip_widget.dart';

/// De knoppen rechts in de balk van de kaart: het weer van nu (met tekst) en
/// de meldingen. Radar en lusplanner hebben een eigen knop met tekst op de
/// kaart.
class MapActionsWidget extends StatelessWidget {
  const MapActionsWidget({
    super.key,
    required this.weather,
    required this.notifications,
    required this.onOpenNotifications,
  });

  /// Het weer van nu.
  final WeatherNowViewModel weather;

  /// Je meldingen.
  final NotificationsViewModel notifications;

  /// Opent de meldingen.
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([weather, notifications]),
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeatherNowChipWidget(weather: weather.weather),
          NotificationBellWidget(
            unreadCount: notifications.unreadCount,
            onPressed: onOpenNotifications,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}
