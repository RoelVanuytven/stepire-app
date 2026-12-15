import 'package:flutter/material.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/widgets/stat_widget.dart';

/// Tijd, afstand en (als ze er zijn) punten van een wandeling naast elkaar.
class WalkStatsWidget extends StatelessWidget {
  const WalkStatsWidget({
    super.key,
    required this.duration,
    required this.distanceMeters,
    this.points,
    this.isLive = false,
  });

  /// Hoe lang de wandeling duurt of duurde.
  final Duration duration;

  /// Afstand in meter.
  final num distanceMeters;

  /// Punten, of `null` om ze niet te tonen (tijdens het opnemen).
  final int? points;

  /// `true` tijdens het opnemen: de tijd telt op tot op de seconde.
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final int? shownPoints = points;
    return Row(
      children: [
        Expanded(
          child: StatWidget(
            icon: Icons.timer_outlined,
            value: isLive
                ? Formatters.clock(duration)
                : Formatters.duration(duration),
            label: 'tijd',
          ),
        ),
        Expanded(
          child: StatWidget(
            icon: Icons.straighten,
            value: Formatters.distance(distanceMeters),
            label: 'afstand',
          ),
        ),
        if (shownPoints != null)
          Expanded(
            child: StatWidget(
              icon: Icons.emoji_events_outlined,
              value: isLive ? '±$shownPoints' : '$shownPoints',
              label: isLive ? 'punten (schatting)' : 'punten',
            ),
          ),
      ],
    );
  }
}
