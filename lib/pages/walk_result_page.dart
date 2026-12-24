import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/weather_bonus.dart';
import 'package:stepire_app/services/share_service.dart';
import 'package:stepire_app/widgets/points_breakdown_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';
import 'package:stepire_app/widgets/street_result_tile_widget.dart';
import 'package:stepire_app/widgets/walk_stats_widget.dart';
import 'package:stepire_app/widgets/weather_bonus_chip_widget.dart';

/// Scherm Resultaat: wat de wandeling opleverde, net na het bewaren.
class WalkResultPage extends StatelessWidget {
  const WalkResultPage({super.key, required this.walk, this.shareService});

  /// De bewaarde wandeling.
  final Walk walk;

  /// Om de wandeling te delen (in tests een nagemaakte).
  final ShareService? shareService;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int conquered = walk.conqueredCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Resultaat')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Text(
              walk.isPending ? 'Wandeling bewaard' : '+${walk.points} punten',
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _summary(conquered),
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (walk.weatherBonus != WeatherBonus.none) ...[
              const SizedBox(height: AppSpacing.sm),
              Center(child: WeatherBonusChipWidget(bonus: walk.weatherBonus)),
            ],
            const SizedBox(height: AppSpacing.xl),
            WalkStatsWidget(
              duration: walk.duration,
              distanceMeters: walk.distanceMeters,
              points: walk.isPending ? null : walk.points,
            ),
            if (walk.breakdown != null && !walk.isPending) ...[
              const SizedBox(height: AppSpacing.lg),
              PointsBreakdownWidget(breakdown: walk.breakdown!),
            ],
            const SizedBox(height: AppSpacing.lg),
            for (final street in walk.streets)
              StreetResultTileWidget(street: street),
            const SizedBox(height: AppSpacing.xl),
            if (!walk.isQueued) ...[
              OutlinedButton.icon(
                onPressed: () =>
                    (shareService ?? ShareService()).shareWalk(walk),
                icon: const Icon(Icons.share),
                label: const Text('Deel je wandeling'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            PrimaryButtonWidget(
              label: 'Klaar',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  String _summary(int conquered) {
    if (walk.isQueued) {
      return 'Bewaard op je gsm: de server was niet bereikbaar. Je wandeling '
          'wordt vanzelf verstuurd zodra het weer kan.';
    }
    if (walk.isPending) {
      return 'De server berekent je punten zo dadelijk. Je ziet ze straks bij '
          'je wandelingen.';
    }
    if (walk.streets.isEmpty) {
      return 'Deze wandeling leverde geen punten op. Enkel wandelen in de '
          'straten van het speelgebied telt, op wandeltempo.';
    }
    if (conquered == 0) {
      return 'Punten in ${walk.streets.length} straten.';
    }
    return conquered == 1
        ? 'Je veroverde 1 straat!'
        : 'Je veroverde $conquered straten!';
  }
}
