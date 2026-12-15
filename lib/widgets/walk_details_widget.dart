import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/weather_bonus.dart';
import 'package:stepire_app/widgets/points_breakdown_widget.dart';
import 'package:stepire_app/widgets/street_result_tile_widget.dart';
import 'package:stepire_app/widgets/track_map_widget.dart';
import 'package:stepire_app/widgets/walk_stats_widget.dart';
import 'package:stepire_app/widgets/weather_bonus_chip_widget.dart';

/// Alles over één wandeling: het spoor op de kaart, tijd, afstand, punten,
/// de notitie en de straten.
class WalkDetailsWidget extends StatelessWidget {
  const WalkDetailsWidget({
    super.key,
    required this.walk,
    this.streets = const [],
  });

  /// Hoogte van de kaart bovenaan.
  static const double mapHeight = 240;

  /// De wandeling.
  final Walk walk;

  /// De straten onder het spoor.
  final List<Street> streets;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? note = walk.note;

    return ListView(
      children: [
        SizedBox(
          height: mapHeight,
          child: TrackMapWidget(track: walk.track, streets: streets),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Formatters.dateTime(walk.startedAt),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              WalkStatsWidget(
                duration: walk.duration,
                distanceMeters: walk.distanceMeters,
                points: walk.isPending ? null : walk.points,
              ),
              if (walk.weatherBonus != WeatherBonus.none) ...[
                const SizedBox(height: AppSpacing.sm),
                WeatherBonusChipWidget(bonus: walk.weatherBonus),
              ],
              if (walk.breakdown != null && !walk.isPending) ...[
                const SizedBox(height: AppSpacing.lg),
                PointsBreakdownWidget(breakdown: walk.breakdown!),
              ],
              if (walk.isPending) ...[
                const SizedBox(height: AppSpacing.lg),
                const Text('De punten van deze wandeling worden nog berekend.'),
              ],
              if (note != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text('Notitie', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(note, style: theme.textTheme.bodyLarge),
              ],
              if (walk.streets.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text('Straten', style: theme.textTheme.titleMedium),
              ],
            ],
          ),
        ),
        for (final street in walk.streets)
          StreetResultTileWidget(street: street),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
