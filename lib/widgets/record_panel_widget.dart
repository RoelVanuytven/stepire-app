import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/widgets/current_street_widget.dart';
import 'package:stepire_app/widgets/record_controls_widget.dart';
import 'package:stepire_app/widgets/walk_stats_widget.dart';

/// Het paneel onder de kaart tijdens het opnemen: melding, huidige straat,
/// tijd/afstand/punten en de knoppen.
class RecordPanelWidget extends StatelessWidget {
  const RecordPanelWidget({
    super.key,
    required this.viewModel,
    required this.onStart,
  });

  /// De opname.
  final RecordWalkViewModel viewModel;

  /// Start (de pagina vraagt eerst nog iets over de batterij).
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final RecordWalkViewModel vm = viewModel;
    final bool isActive =
        vm.status == RecordStatus.recording || vm.status == RecordStatus.paused;
    return Column(
      children: [
        if (vm.errorMessage != null) ...[
          Text(
            vm.errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (vm.missedMeters > 0) ...[
          Text(
            'Je gsm heeft de opname onderweg stilgelegd: ongeveer '
            '${vm.missedMeters.round()} m telt niet mee. Zet de '
            'batterijoptimalisatie voor Stepire uit (Instellingen > Apps > '
            'Stepire > Batterij > Onbeperkt) en houd de melding van Stepire '
            'aan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (isActive && vm.pointFilter.isTooInaccurate) ...[
          Text(
            'Dit toestel kan nu niet meetellen: je GPS is onnauwkeuriger dan '
            '25 m. Ga in open lucht staan of zet de nauwkeurige locatie aan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (isActive && vm.streets?.currentStreet != null) ...[
          CurrentStreetWidget(
            street: vm.streets!.currentStreet,
            percent: vm.streets!.currentCoveragePercent,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        WalkStatsWidget(
          duration: vm.elapsed,
          distanceMeters: vm.distanceMeters,
          points: isActive ? vm.estimatedPoints : null,
          isLive: true,
        ),
        if (vm.status == RecordStatus.paused) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Gepauzeerd: je spoor en tijd staan stil.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        RecordControlsWidget(
          status: vm.status,
          canRetrySave: vm.pointCount >= 2,
          onStart: onStart,
          onStop: vm.stop,
          onRetrySave: vm.save,
          onPause: vm.pause,
          onResume: vm.resume,
        ),
      ],
    );
  }
}
