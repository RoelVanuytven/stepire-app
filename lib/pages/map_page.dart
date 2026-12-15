import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/pages/rankings_page.dart';
import 'package:stepire_app/services/geolocator_location_service.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/map_service.dart';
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
  GameEventsViewModel? _events;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      // De kaart gebruikt dezelfde ApiClient als het inloggen: die stuurt het
      // token mee en logt uit als de backend het weigert.
      final AuthViewModel auth = AuthScopeWidget.read(context);
      _viewModel = MapViewModel(
        mapService: MapService(apiClient: auth.apiClient),
        locationService: widget.locationService ?? GeolocatorLocationService(),
      );
      unawaited(_viewModel!.start());
      // Na een wandeling: de straten opnieuw laden, met de nieuwe kleuren.
      _events = GameEventsScopeWidget.maybeOf(context)
        ?..addListener(_onWalkSaved);
    }
  }

  void _onWalkSaved() {
    unawaited(_viewModel?.reloadStreets());
  }

  @override
  void dispose() {
    _events?.removeListener(_onWalkSaved);
    _viewModel?.dispose();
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
      appBar: AppBar(title: const Text('Kaart')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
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
        onShowRanking: _showRanking,
      ),
    };
  }
}
