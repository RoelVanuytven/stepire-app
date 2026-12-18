import 'package:flutter/material.dart';
import 'package:stepire_app/viewmodels/track_point_filter.dart';
import 'package:stepire_app/models/privacy_zone.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/widgets/record_map_widget.dart';
import 'package:stepire_app/viewmodels/group_walk_pinger.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/models/group_walk.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';
import 'package:stepire_app/viewmodels/game_events_view_model.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/services/geolocator_location_service.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/battery_service.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';
import 'package:stepire_app/viewmodels/walk_streets_view_model.dart';
import 'package:stepire_app/services/weather_service.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/offline_services.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/pages/walk_result_page.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/recording_notification_service.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/live_notification_updater.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/battery_prompt_widget.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/record_panel_widget.dart';
import 'package:stepire_app/widgets/voice_guide_bar_widget.dart';
import 'package:stepire_app/models/planned_loop.dart';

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
    this.batteryService,
    this.groupWalk,
    this.groupWalkService,
    this.plannedRoute = const [],
    this.plannedLoop,
    this.privacyZone,
  });

  /// Om de wandeling te bewaren.
  final WalkService walkService;

  /// Om de plaats te meten.
  final LocationService locationService;

  /// Voor de straten onder je spoor en de puntenschatting (optioneel).
  final MapService? mapService;

  /// Voor de weerbonus van nu (optioneel).
  final WeatherService? weatherService;

  /// Om te vragen de batterijoptimalisatie uit te zetten (optioneel).
  final BatteryService? batteryService;

  /// De groepswandeling waaraan je deelneemt, of null.
  final GroupWalk? groupWalk;

  /// Om je plaats om de minuut door te geven bij een groepswandeling.
  final GroupWalkService? groupWalkService;

  /// De lus die je koos in de lusplanner, of leeg.
  final List<LatLng> plannedRoute;

  /// Dezelfde lus met de afslagen voor de gesproken route, of null.
  final PlannedLoop? plannedLoop;

  /// Punten in deze zone gaan niet naar de server, of null.
  final PrivacyZone? privacyZone;

  /// Opent het opnamescherm met de diensten van de ingelogde speler. Na het
  /// bewaren worden de kaart, de wandelingen en je profiel bijgewerkt.
  static Future<Walk?> open(
    BuildContext context, {
    LocationService? locationService,
    GroupWalk? groupWalk,
    List<LatLng> plannedRoute = const [],
    PlannedLoop? plannedLoop,
  }) async {
    final AuthViewModel auth = AuthScopeWidget.read(context);
    final GameEventsViewModel? events = GameEventsScopeWidget.maybeOf(context);
    final ApiClient apiClient = auth.apiClient;
    final NavigatorState navigator = Navigator.of(context);
    final PrivacyZone? zone = await OfflineServices.privacy?.load();
    final Walk? saved = await navigator.push<Walk>(
      MaterialPageRoute(
        builder: (_) => RecordWalkPage(
          walkService: WalkService(
            apiClient: apiClient,
            queue: OfflineServices.queue,
          ),
          locationService: locationService ?? GeolocatorLocationService(),
          mapService: MapService(
            apiClient: apiClient,
            offline: OfflineServices.map,
            tiles: OfflineServices.tiles,
          ),
          weatherService: WeatherService(apiClient: apiClient),
          batteryService: BatteryService(),
          groupWalk: groupWalk,
          groupWalkService: GroupWalkService(apiClient: apiClient),
          plannedRoute: plannedRoute,
          plannedLoop: plannedLoop,
          privacyZone: zone,
        ),
      ),
    );
    if (saved == null) return null;
    events?.notifyWalkSaved();
    try {
      await auth.refreshProfile();
    } on ApiException {
      // Geen verbinding: het profiel wordt later bijgewerkt.
    }
    return saved;
  }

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
    groupPinger: widget.groupWalk == null || widget.groupWalkService == null
        ? null
        : GroupWalkPinger(
            groupWalkService: widget.groupWalkService!,
            groupWalkId: widget.groupWalk!.groupWalkId,
          ),
    pointFilter: TrackPointFilter(zone: widget.privacyZone),
  );

  late final LiveNotificationUpdater _live = LiveNotificationUpdater(
    viewModel: _viewModel,
    service: RecordingNotificationService(),
  );

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onChanged);
    _viewModel.prepare();
    _live.start();
  }

  @override
  void dispose() {
    _live.dispose();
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
  /// Bij de eerste start: vragen of Stepire zonder batterijoptimalisatie
  /// mag werken, zodat de opname blijft lopen met het scherm uit.
  Future<void> _start() async {
    await BatteryPromptWidget.askIfNeeded(context, widget.batteryService);
    if (mounted) await _viewModel.start();
  }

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
            appBar: AppBar(
              title: Text(
                widget.groupWalk == null
                    ? 'Wandeling opnemen'
                    : 'Groepswandeling',
              ),
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: RecordMapWidget(
                      viewModel: vm,
                      playerColorHex: AuthScopeWidget.of(context).player?.color,
                      playerName: AuthScopeWidget.of(
                        context,
                      ).player?.playerName,
                      groupName: widget.groupWalk?.groupName,
                      plannedRoute: widget.plannedRoute,
                    ),
                  ),
                  VoiceGuideBarWidget(viewModel: vm, loop: widget.plannedLoop),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: RecordPanelWidget(viewModel: vm, onStart: _start),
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
