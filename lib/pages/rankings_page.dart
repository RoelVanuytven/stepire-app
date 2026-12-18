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
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/club_ranking_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/my_rank_bar_widget.dart';
import 'package:stepire_app/widgets/ranking_area_sheet_widget.dart';
import 'package:stepire_app/widgets/ranking_scope_bar_widget.dart';
import 'package:stepire_app/widgets/ranking_list_widget.dart';

/// Scherm Rankings: wie heeft het grootste rijk of de meeste punten per
/// straat, deelgemeente, gemeente, provincie en land. Eén rij filters: de
/// knop met het gebied (opent een keuzepaneel) en de schakelaar Rijk/Punten.
/// Zoeken op spelersnaam via het vergrootglas in de titelbalk; je eigen
/// plaats staat vast onderaan.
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

class _RankingsPageState extends State<RankingsPage>
    with SingleTickerProviderStateMixin {
  RankingsViewModel? _viewModel;
  ClubRankingViewModel? _clubs;
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(_onTab);
  final TextEditingController _searchText = TextEditingController();
  bool _searching = false;

  /// Zoeken hoort bij de tab Spelers: op de andere tab sluit het veld.
  void _onTab() {
    if (_tabs.index != 0 && _searching) {
      _closeSearch();
    } else {
      setState(() {});
    }
  }

  void _closeSearch() {
    _searchText.clear();
    _viewModel?.search('');
    setState(() => _searching = false);
  }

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
    _tabs.dispose();
    _searchText.dispose();
    _viewModel?.dispose();
    _clubs?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RankingsViewModel vm = _viewModel!;
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchText,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  color: Theme.of(context).appBarTheme.foregroundColor,
                ),
                cursorColor: Theme.of(context).appBarTheme.foregroundColor,
                decoration: InputDecoration(
                  hintText: 'Zoeken op spelersnaam',
                  hintStyle: TextStyle(
                    color: Theme.of(context).appBarTheme.foregroundColor,
                  ),
                  filled: false,
                  border: InputBorder.none,
                ),
                onChanged: vm.search,
              )
            : const Text('Rankings'),
        actions: [
          if (_searching)
            IconButton(
              tooltip: 'Zoeken sluiten',
              icon: const Icon(Icons.close),
              onPressed: _closeSearch,
            )
          else if (_tabs.index == 0)
            IconButton(
              tooltip: 'Zoeken op spelersnaam',
              icon: const Icon(Icons.search),
              onPressed: () => setState(() => _searching = true),
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Spelers'),
            Tab(text: 'Verenigingen'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabs,
          children: [
            ListenableBuilder(
              listenable: vm,
              builder: (context, _) => _players(vm),
            ),
            ClubRankingWidget(viewModel: _clubs!),
          ],
        ),
      ),
    );
  }

  Widget _players(RankingsViewModel vm) {
    final RankingEntry? mine = vm.errorMessage == null ? vm.myEntry : null;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: RankingScopeBarWidget(
            areaName: vm.areaName,
            level: vm.level,
            type: vm.type,
            onPickArea: () => RankingAreaSheetWidget.show(context, vm),
            onTypeChanged: vm.changeType,
          ),
        ),
        Expanded(child: _list(vm)),
        if (mine != null) MyRankBarWidget(entry: mine, type: vm.type),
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
