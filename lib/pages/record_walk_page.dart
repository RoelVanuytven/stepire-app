import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/pages/walk_result_page.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/record_controls_widget.dart';
import 'package:stepire_app/widgets/track_map_widget.dart';
import 'package:stepire_app/widgets/walk_stats_widget.dart';

/// Scherm Wandeling opnemen: kaart met je spoor, tijd en afstand, en de knop
/// Start/Stoppen. Na het bewaren komt het resultaat in de plaats van dit
/// scherm; het scherm eronder krijgt de bewaarde wandeling terug.
class RecordWalkPage extends StatefulWidget {
  const RecordWalkPage({
    super.key,
    required this.walkService,
    required this.locationService,
  });

  /// Om de wandeling te bewaren.
  final WalkService walkService;

  /// Om de plaats te meten.
  final LocationService locationService;

  @override
  State<RecordWalkPage> createState() => _RecordWalkPageState();
}

class _RecordWalkPageState extends State<RecordWalkPage> {
  late final RecordWalkViewModel _viewModel = RecordWalkViewModel(
    walkService: widget.walkService,
    locationService: widget.locationService,
  );

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (_viewModel.status == RecordStatus.saved) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WalkResultPage(walk: _viewModel.savedWalk!),
        ),
        result: _viewModel.savedWalk,
      );
    }
  }

  /// Terug tijdens een opname: eerst vragen of de wandeling weg mag.
  Future<void> _confirmLeave() async {
    final NavigatorState navigator = Navigator.of(context);
    final bool leave = await ConfirmDialogWidget.show(
      context,
      title: 'Wandeling stoppen?',
      message: 'Deze wandeling is nog niet bewaard en gaat verloren.',
      confirmLabel: 'Niet bewaren',
      isDestructive: true,
    );
    if (leave && mounted) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final RecordWalkViewModel vm = _viewModel;
        return PopScope(
          canPop: !vm.hasUnsavedWalk,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmLeave();
          },
          child: Scaffold(
            appBar: AppBar(title: const Text('Wandeling opnemen')),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: TrackMapWidget(
                      track: vm.track,
                      follow: true,
                      playerColorHex: AuthScopeWidget.of(context).player?.color,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        if (vm.errorMessage != null) ...[
                          Text(
                            vm.errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        WalkStatsWidget(
                          duration: vm.elapsed,
                          distanceMeters: vm.distanceMeters,
                          isLive: true,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        RecordControlsWidget(
                          status: vm.status,
                          canRetrySave: vm.pointCount >= 2,
                          onStart: vm.start,
                          onStop: vm.stop,
                          onRetrySave: vm.save,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
