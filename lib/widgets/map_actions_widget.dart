import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/notifications_view_model.dart';
import 'package:stepire_app/viewmodels/radar_view_model.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';
import 'package:stepire_app/widgets/notification_bell_widget.dart';
import 'package:stepire_app/widgets/weather_now_chip_widget.dart';

/// De knoppen rechts in de balk van de kaart: weer van nu, radar,
/// lusplanner en meldingen.
class MapActionsWidget extends StatelessWidget {
  const MapActionsWidget({
    super.key,
    required this.weather,
    required this.radar,
    required this.notifications,
    required this.onPlanLoop,
    required this.onOpenNotifications,
  });

  /// Het weer van nu.
  final WeatherNowViewModel weather;

  /// Radar aan of uit.
  final RadarViewModel radar;

  /// Je meldingen.
  final NotificationsViewModel notifications;

  /// Opent de lusplanner.
  final VoidCallback onPlanLoop;

  /// Opent de meldingen.
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([weather, radar, notifications]),
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeatherNowChipWidget(weather: weather.weather),
          IconButton(
            tooltip: radar.isOn ? 'Radar uit' : 'Radar aan',
            isSelected: radar.isOn,
            icon: const Icon(Icons.radar),
            onPressed: radar.toggle,
          ),
          IconButton(
            tooltip: 'Plan een lus',
            icon: const Icon(Icons.route),
            onPressed: onPlanLoop,
          ),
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
