import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:stepire_app/widgets/map_actions_widget.dart';
import 'package:stepire_app/widgets/map_buttons_widget.dart';
import 'package:stepire_app/widgets/radar_toggle_widget.dart';
import 'package:stepire_app/viewmodels/radar_view_model.dart';
import 'package:stepire_app/services/game_service.dart';
import 'package:stepire_app/widgets/loop_planner_sheet_widget.dart';
import 'package:stepire_app/viewmodels/loop_planner_view_model.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/viewmodels/treasure_view_model.dart';
import 'package:stepire_app/viewmodels/notifications_view_model.dart';
import 'package:stepire_app/services/treasure_service.dart';
import 'package:stepire_app/services/notification_service.dart';
import 'package:stepire_app/pages/notifications_page.dart';
import 'package:latlong2/latlong.dart';
import 'package:stepire_app/viewmodels/weather_now_view_model.dart';
import 'package:stepire_app/services/weather_service.dart';
import 'package:stepire_app/pages/record_walk_page.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/pages/rankings_page.dart';
import 'package:stepire_app/pages/street_story_page.dart';
import 'package:stepire_app/services/geolocator_location_service.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/offline_services.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/viewmodels/game_events_view_model.dart';
import 'package:stepire_app/viewmodels/map_status.dart';
import 'package:stepire_app/viewmodels/map_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/location_permission_widget.dart';
import 'package:stepire_app/widgets/map_view_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';

/// Scherm Kaart: de spelkaart met de straten in de kleur van hun eigenaar.
///
/// Het scherm zet enkel widgets samen. Wat er getoond wordt, beslist het
/// [MapViewModel]: uitleg over de locatie, laden, een fout of de kaart.
class MapPage extends StatefulWidget {
  const MapPage({super.key, this.locationService});

  /// In tests geef je hier een nagemaakte locatiedienst mee.
  final LocationService? locationService;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  MapViewModel? _viewModel;
  WeatherNowViewModel? _weather;
  TreasureViewModel? _treasure;
  NotificationsViewModel? _notifications;
  LoopPlannerViewModel? _loops;
  RadarViewModel? _radar;
  GameEventsViewModel? _events;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      // De kaart gebruikt dezelfde ApiClient als het inloggen: die stuurt het
      // token mee en logt uit als de backend het weigert.
      final AuthViewModel auth = AuthScopeWidget.read(context);
      _viewModel = MapViewModel(
        mapService: MapService(
          apiClient: auth.apiClient,
          offline: OfflineServices.map,
          tiles: OfflineServices.tiles,
        ),
        locationService: widget.locationService ?? GeolocatorLocationService(),
      );
      _weather = WeatherNowViewModel(
        weatherService: WeatherService(apiClient: auth.apiClient),
      );
      _treasure = TreasureViewModel(
        treasureService: TreasureService(apiClient: auth.apiClient),
      );
      _notifications = NotificationsViewModel(
        notificationService: NotificationService(apiClient: auth.apiClient),
      );
      unawaited(_notifications!.refresh());
      _radar = RadarViewModel(
        gameService: GameService(apiClient: auth.apiClient),
      );
      _loops = LoopPlannerViewModel(
        mapService: MapService(apiClient: auth.apiClient),
      );
      _viewModel!.addListener(_onMapChanged);
      unawaited(_viewModel!.start());
      // Na een wandeling: de straten opnieuw laden, met de nieuwe kleuren.
      _events = GameEventsScopeWidget.maybeOf(context)
        ?..addListener(_onWalkSaved);
    }
  }

  /// Zodra de kaart weet waar je bent: het weer daar ophalen (hoogstens om
  /// de 10 minuten, dat regelt het viewmodel).
  void _onMapChanged() {
    final MapViewModel viewModel = _viewModel!;
    if (viewModel.status != MapStatus.ready) return;
    unawaited(_weather?.update(viewModel.playerPosition ?? viewModel.center));
    final LatLng? here = viewModel.playerPosition;
    if (here != null) unawaited(_treasure?.update(here));
  }

  /// Na een wandeling: nieuwe kleuren, misschien een gevonden kist en nieuwe
  /// meldingen.
  void _onWalkSaved() {
    unawaited(_viewModel?.reloadStreets());
    unawaited(_treasure?.reload());
    unawaited(_notifications?.refresh());
  }

  /// Onderblad "Plan een lus" rond je plaats (of het midden van de kaart).
  Future<void> _planLoop() async {
    final MapViewModel map = _viewModel!;
    unawaited(_loops!.plan(map.playerPosition ?? map.center));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: LoopPlannerSheetWidget(
            viewModel: _loops!,
            onSelected: (loop) {
              _loops!.select(loop);
              Navigator.of(sheet).pop();
            },
          ),
        ),
      ),
    );
  }

  Future<void> _startWalk() async {
    final PlannedLoop? loop = _loops?.selected;
    await RecordWalkPage.open(
      context,
      locationService: widget.locationService,
      plannedRoute: loop?.line ?? const [],
      plannedLoop: loop,
    );
    _loops?.clear();
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsPage(viewModel: _notifications!),
      ),
    );
  }

  @override
  void dispose() {
    _events?.removeListener(_onWalkSaved);
    _viewModel?.removeListener(_onMapChanged);
    _viewModel?.dispose();
    _weather?.dispose();
    _treasure?.dispose();
    _notifications?.dispose();
    _loops?.dispose();
    _radar?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  /// Opent de ranking van een straat (met een terugknop naar de kaart).
  void _showRanking(Street street) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RankingsPage(street: street)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MapViewModel viewModel = _viewModel!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kaart'),
        actions: [
          MapActionsWidget(
            weather: _weather!,
            notifications: _notifications!,
            onOpenNotifications: _openNotifications,
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: ListenableBuilder(
        listenable: _loops!,
        builder: (context, _) => MapButtonsWidget(
          showPlanLoop: _loops!.selected == null,
          onPlanLoop: _planLoop,
          onStartWalk: _startWalk,
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            viewModel,
            _treasure!,
            _loops!,
            _radar!,
          ]),
          builder: (context, _) => _body(context, viewModel),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, MapViewModel viewModel) {
    return switch (viewModel.status) {
      MapStatus.starting => const LoadingWidget(label: 'Kaart openen…'),
      MapStatus.needsPermission => LocationPermissionWidget(
        isDeniedForever: viewModel.access.isDeniedForever,
        onAllow: viewModel.allowLocation,
        onOpenSettings: viewModel.openLocationSettings,
        onSkip: viewModel.continueWithoutLocation,
      ),
      MapStatus.error => MessageWidget(
        icon: Icons.cloud_off,
        title: 'De kaart is niet bereikbaar',
        message: viewModel.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: viewModel.start,
        isError: true,
      ),
      MapStatus.ready => MapViewWidget(
        viewModel: viewModel,
        mapController: _mapController,
        playerColorHex: AuthScopeWidget.of(context).player?.color ?? '',
        playerName: AuthScopeWidget.of(context).player?.playerName,
        onShowRanking: _showRanking,
        onShowStory: (street) => StreetStoryPage.open(context, street),
        treasure: _treasure!.visible,
        loop: _loops!.selected,
        onStartLoop: _startWalk,
        onClearLoop: _loops!.clear,
        radar: _radar!.radar,
        topRight: RadarToggleWidget(radar: _radar!),
      ),
    };
  }
}
