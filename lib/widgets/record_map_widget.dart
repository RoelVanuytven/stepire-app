import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/widgets/track_map_widget.dart';
import 'package:stepire_app/widgets/weather_now_chip_widget.dart';

/// De kaart tijdens het opnemen: straten, je spoor, de geplande lus (als je
/// er een koos) en bovenaan het weer van nu en met welke groep je wandelt.
class RecordMapWidget extends StatelessWidget {
  const RecordMapWidget({
    super.key,
    required this.viewModel,
    this.playerColorHex,
    this.playerName,
    this.groupName,
    this.plannedRoute = const [],
  });

  /// De opname.
  final RecordWalkViewModel viewModel;

  /// Jouw kleur, voor je marker.
  final String? playerColorHex;

  /// Naam van de speler: zijn straten springen eruit.
  final String? playerName;

  /// Naam van de groep bij een groepswandeling, of null.
  final String? groupName;

  /// De gekozen lus, of leeg.
  final List<LatLng> plannedRoute;

  @override
  Widget build(BuildContext context) {
    final RecordWalkViewModel vm = viewModel;
    return Stack(
      children: [
        TrackMapWidget(
          track: vm.track,
          follow: true,
          center: vm.startPosition,
          streets: vm.streets?.streets ?? const [],
          plannedRoute: plannedRoute,
          playerColorHex: playerColorHex,
          playerName: playerName,
        ),
        Positioned(
          top: AppSpacing.sm,
          left: AppSpacing.sm,
          right: AppSpacing.sm,
          child: Wrap(
            spacing: AppSpacing.sm,
            children: [
              WeatherNowChipWidget(weather: vm.weather?.weather),
              if (groupName != null)
                Chip(
                  avatar: const Icon(Icons.groups),
                  label: Text('Met $groupName'),
                ),
              if (plannedRoute.isNotEmpty)
                const Chip(
                  avatar: Icon(Icons.route),
                  label: Text('Geplande lus'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
