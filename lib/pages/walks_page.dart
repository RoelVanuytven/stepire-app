import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/pages/record_walk_page.dart';
import 'package:stepire_app/pages/walk_detail_page.dart';
import 'package:stepire_app/services/geolocator_location_service.dart';
import 'package:stepire_app/services/location_service.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/services/weather_service.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/viewmodels/walks_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/walk_list_widget.dart';
import 'package:stepire_app/widgets/walk_search_bar_widget.dart';
import 'package:stepire_app/widgets/walk_sort_widget.dart';

/// Scherm Wandelingen: een wandeling starten en je eigen wandelingen
/// bekijken, zoeken en sorteren.
class WalksPage extends StatefulWidget {
  const WalksPage({super.key, this.locationService});

  /// In tests geef je hier een nagemaakte locatiedienst mee.
  final LocationService? locationService;

  @override
  State<WalksPage> createState() => _WalksPageState();
}

class _WalksPageState extends State<WalksPage> {
  late WalkService _walkService;
  late MapService _mapService;
  late WeatherService _weatherService;
  late LocationService _locationService;
  WalksViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      final ApiClient apiClient = AuthScopeWidget.read(context).apiClient;
      _walkService = WalkService(apiClient: apiClient);
      _mapService = MapService(apiClient: apiClient);
      _weatherService = WeatherService(apiClient: apiClient);
      _locationService = widget.locationService ?? GeolocatorLocationService();
      _viewModel = WalksViewModel(walkService: _walkService)..load();
    }
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    super.dispose();
  }

  Future<void> _record() async {
    final Walk? saved = await Navigator.of(context).push<Walk>(
      MaterialPageRoute(
        builder: (_) => RecordWalkPage(
          walkService: _walkService,
          locationService: _locationService,
          mapService: _mapService,
          weatherService: _weatherService,
        ),
      ),
    );
    if (saved == null || !mounted) return;
    GameEventsScopeWidget.maybeOf(context)?.notifyWalkSaved();
    await _viewModel!.load();
  }

  Future<void> _open(Walk walk) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WalkDetailPage(
          walkId: walk.walkId,
          walkService: _walkService,
          mapService: _mapService,
        ),
      ),
    );
    if (mounted) await _viewModel!.load();
  }

  @override
  Widget build(BuildContext context) {
    final WalksViewModel vm = _viewModel!;
    return Scaffold(
      appBar: AppBar(title: const Text('Wandelingen')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _record,
        icon: const Icon(Icons.directions_walk),
        label: const Text('Wandeling starten'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WalkSearchBarWidget(onChanged: vm.search),
                    const SizedBox(height: AppSpacing.sm),
                    WalkSortWidget(selected: vm.sort, onChanged: vm.changeSort),
                  ],
                ),
              ),
              Expanded(child: _list(vm)),
            ],
          ),
        ),
      ),
    );
  }

  /// De vier toestanden: laden, fout, leeg, gevuld.
  Widget _list(WalksViewModel vm) {
    if (vm.isLoading && vm.walks.isEmpty) {
      return const LoadingWidget(label: 'Wandelingen laden…');
    }
    if (vm.errorMessage != null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Wandelingen niet geladen',
        message: vm.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: vm.load,
        isError: true,
      );
    }
    if (vm.isEmpty) {
      return vm.isSearching
          ? MessageWidget(
              icon: Icons.search_off,
              title: 'Niets gevonden',
              message: 'Geen wandeling met "${vm.query.trim()}" in de naam.',
            )
          : const MessageWidget(
              icon: Icons.directions_walk,
              title: 'Nog geen wandelingen',
              message:
                  'Tik op "Wandeling starten" en verover je eerste straat.',
            );
    }
    return WalkListWidget(walks: vm.walks, onTap: _open, onRefresh: vm.load);
  }
}
