import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/weather_now_chip_widget.dart';
import 'package:stepire_app/widgets/current_street_widget.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';
import 'package:stepire_app/viewmodels/walk_streets_view_model.dart';
import 'package:stepire_app/services/weather_service.dart';
import 'package:stepire_app/services/map_service.dart';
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
    this.mapService,
    this.weatherService,
  });

  /// Om de wandeling te bewaren.
  final WalkService walkService;

  /// Om de plaats te meten.
  final LocationService locationService;

  /// Voor de straten onder je spoor en de puntenschatting (optioneel).
  final MapService? mapService;

  /// Voor de weerbonus van nu (optioneel).
  final WeatherService? weatherService;

  @override
  State<RecordWalkPage> createState() => _RecordWalkPageState();
}

class _RecordWalkPageState extends State<RecordWalkPage> {
  late final RecordWalkViewModel _viewModel = RecordWalkViewModel(
    walkService: widget.walkService,
    locationService: widget.locationService,
    streets: widget.mapService == null
        ? null
        : WalkStreetsViewModel(mapService: widget.mapService!),
    weather: widget.weatherService == null
        ? null
        : WeatherNowViewModel(weatherService: widget.weatherService!),
  );

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onChanged);
    _viewModel.prepare();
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
    final RecordWalkViewModel vm = _viewModel;
    return ListenableBuilder(
      listenable: Listenable.merge([
        vm,
        if (vm.streets != null) vm.streets!,
        if (vm.weather != null) vm.weather!,
      ]),
      builder: (context, _) {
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
                  Expanded(child: _map(vm)),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: _panel(vm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _map(RecordWalkViewModel vm) {
    return Stack(
      children: [
        TrackMapWidget(
          track: vm.track,
          follow: true,
          center: vm.startPosition,
          streets: vm.streets?.streets ?? const [],
          playerColorHex: AuthScopeWidget.of(context).player?.color,
        ),
        Positioned(
          top: AppSpacing.sm,
          left: AppSpacing.sm,
          child: WeatherNowChipWidget(weather: vm.weather?.weather),
        ),
      ],
    );
  }

  Widget _panel(RecordWalkViewModel vm) {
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
          onStart: vm.start,
          onStop: vm.stop,
          onRetrySave: vm.save,
          onPause: vm.pause,
          onResume: vm.resume,
        ),
      ],
    );
  }
}
