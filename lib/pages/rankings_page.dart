import 'package:flutter/material.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/models/municipality_empire.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/services/game_service.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/services/ranking_service.dart';
import 'package:stepire_app/viewmodels/club_ranking_view_model.dart';
import 'package:stepire_app/viewmodels/rankings_view_model.dart';
import 'package:stepire_app/widgets/area_picker_widget.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/club_ranking_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/ranking_filters_widget.dart';
import 'package:stepire_app/widgets/ranking_list_widget.dart';
import 'package:stepire_app/widgets/search_field_widget.dart';

/// Scherm Rankings: wie heeft het grootste rijk of de meeste punten per
/// straat, deelgemeente en gemeente. Zoeken op spelersnaam, filteren op
/// niveau en sorteren op rijk of punten.
///
/// Als tab zonder straat; vanuit de kaart met een [street] (ranking van die
/// straat, met een terugknop).
class RankingsPage extends StatefulWidget {
  const RankingsPage({super.key, this.street});

  /// De straat waarvan de ranking getoond wordt, of `null`.
  final Street? street;

  @override
  State<RankingsPage> createState() => _RankingsPageState();
}

class _RankingsPageState extends State<RankingsPage> {
  RankingsViewModel? _viewModel;
  ClubRankingViewModel? _clubs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      final auth = AuthScopeWidget.read(context);
      final apiClient = auth.apiClient;
      _viewModel = RankingsViewModel(
        rankingService: RankingService(apiClient: apiClient),
        mapService: MapService(apiClient: apiClient),
        street: widget.street,
        gameService: GameService(apiClient: apiClient),
        homeMunicipalityId: _biggestEmpire(auth.player),
      )..start();
      _clubs = ClubRankingViewModel(
        groupWalkService: GroupWalkService(apiClient: apiClient),
      )..load();
    }
  }

  /// De gemeente waar de speler het meeste bezit, of null.
  String? _biggestEmpire(Player? player) {
    MunicipalityEmpire? best;
    for (final MunicipalityEmpire item
        in player?.empireByMunicipality ?? const <MunicipalityEmpire>[]) {
      if (best == null || item.empireMeters > best.empireMeters) best = item;
    }
    return best?.municipalityId;
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    _clubs?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RankingsViewModel vm = _viewModel!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Rankings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Spelers'),
              Tab(text: 'Verenigingen'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              ListenableBuilder(
                listenable: vm,
                builder: (context, _) => _players(vm),
              ),
              ClubRankingWidget(viewModel: _clubs!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _players(RankingsViewModel vm) {
    return Column(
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
              RankingFiltersWidget(
                level: vm.level,
                type: vm.type,
                onLevelChanged: vm.changeLevel,
                onTypeChanged: vm.changeType,
              ),
              const SizedBox(height: AppSpacing.md),
              AreaPickerWidget(
                level: vm.level,
                municipalities: vm.municipalities,
                municipality: vm.municipality,
                district: vm.district,
                street: vm.street,
                onMunicipalityChanged: vm.selectMunicipality,
                onDistrictChanged: vm.selectDistrict,
              ),
              const SizedBox(height: AppSpacing.md),
              SearchFieldWidget(
                label: 'Zoeken op spelersnaam',
                onChanged: vm.search,
              ),
            ],
          ),
        ),
        Expanded(child: _list(vm)),
      ],
    );
  }

  Widget _list(RankingsViewModel vm) {
    if (vm.isLoading && vm.entries.isEmpty) {
      return const LoadingWidget(label: 'Ranking laden…');
    }
    if (vm.errorMessage != null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Ranking niet geladen',
        message: vm.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: vm.retry,
        isError: true,
      );
    }
    if (vm.needsStreet) {
      return const MessageWidget(
        icon: Icons.map_outlined,
        title: 'Kies een straat',
        message: 'Open de kaart, tik op een straat en kies "Ranking".',
      );
    }
    if (vm.isEmpty) {
      return vm.isSearching
          ? MessageWidget(
              icon: Icons.search_off,
              title: 'Niemand gevonden',
              message: 'Geen speler met "${vm.query.trim()}" in de naam.',
            )
          : const MessageWidget(
              icon: Icons.emoji_events_outlined,
              title: 'Nog niemand in deze ranking',
              message: 'Wandel hier en wees de eerste.',
            );
    }
    return RankingListWidget(
      entries: vm.entries,
      onRefresh: vm.load,
      type: vm.type,
      onReport: (entry) => _report(vm, entry),
    );
  }

  /// Meldknop: lang drukken op een andere speler.
  Future<void> _report(RankingsViewModel vm, RankingEntry entry) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool confirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Naam melden?',
      message:
          'Vind je de naam "${entry.playerName}" ongepast? Dan bekijken we '
          'ze. De speler ziet niet wie meldde.',
      confirmLabel: 'Melden',
    );
    if (!confirmed) return;
    final String result = await vm.reportPlayer(entry.playerName);
    messenger.showSnackBar(SnackBar(content: Text(result)));
  }
}
