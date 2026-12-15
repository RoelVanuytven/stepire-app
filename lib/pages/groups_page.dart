import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/join_group_walk_dialog_widget.dart';
import 'package:stepire_app/viewmodels/group_walk_view_model.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/pages/group_walk_page.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/pages/group_detail_page.dart';
import 'package:stepire_app/pages/group_form_page.dart';
import 'package:stepire_app/services/group_service.dart';
import 'package:stepire_app/viewmodels/groups_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/group_filter_widget.dart';
import 'package:stepire_app/widgets/group_list_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/search_field_widget.dart';

/// Scherm Groepen: groepen zoeken, filteren op je eigen groepen, een groep
/// maken en er een openen (aansluiten, aanpassen, verwijderen).
class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  late GroupService _groupService;
  GroupsViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel == null) {
      _groupService = GroupService(
        apiClient: AuthScopeWidget.read(context).apiClient,
      );
      _viewModel = GroupsViewModel(groupService: _groupService)..load();
    }
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final Group? created = await Navigator.of(context).push<Group>(
      MaterialPageRoute(
        builder: (_) => GroupFormPage(groupService: _groupService),
      ),
    );
    if (created == null || !mounted) return;
    await _open(created);
  }

  /// "Ik wandel mee": code typen, meedoen en het scherm van de
  /// groepswandeling openen.
  Future<void> _joinWalk() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final String? code = await JoinGroupWalkDialogWidget.show(context);
    if (code == null || !mounted) return;
    final GroupWalkViewModel walk = GroupWalkViewModel(
      groupWalkService: GroupWalkService(
        apiClient: AuthScopeWidget.read(context).apiClient,
      ),
    );
    if (!await walk.join(code)) {
      messenger.showSnackBar(SnackBar(content: Text(walk.errorMessage ?? '')));
      walk.dispose();
      return;
    }
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => GroupWalkPage(viewModel: walk)),
    );
    if (mounted) await _viewModel!.load();
  }

  Future<void> _open(Group group) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => GroupDetailPage(
          groupId: group.groupId,
          groupService: _groupService,
        ),
      ),
    );
    if (mounted) await _viewModel!.load();
  }

  @override
  Widget build(BuildContext context) {
    final GroupsViewModel vm = _viewModel!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groepen'),
        actions: [
          TextButton.icon(
            onPressed: _joinWalk,
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Ik wandel mee'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _create,
        icon: const Icon(Icons.group_add_outlined),
        label: const Text('Groep maken'),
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
                    SearchFieldWidget(
                      label: 'Zoeken op groepsnaam',
                      onChanged: vm.search,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    GroupFilterWidget(
                      mine: vm.mine,
                      onChanged: (mine) => vm.changeFilter(onlyMine: mine),
                    ),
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
  Widget _list(GroupsViewModel vm) {
    if (vm.isLoading && vm.groups.isEmpty) {
      return const LoadingWidget(label: 'Groepen laden…');
    }
    if (vm.errorMessage != null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Groepen niet geladen',
        message: vm.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: vm.load,
        isError: true,
      );
    }
    if (vm.isEmpty) {
      if (vm.isSearching) {
        return MessageWidget(
          icon: Icons.search_off,
          title: 'Niets gevonden',
          message: 'Geen groep met "${vm.query.trim()}" in de naam.',
        );
      }
      return MessageWidget(
        icon: Icons.groups_outlined,
        title: vm.mine ? 'Je zit nog in geen groep' : 'Nog geen groepen',
        message: 'Tik op "Groep maken" en nodig je club of vrienden uit.',
      );
    }
    return GroupListWidget(groups: vm.groups, onTap: _open, onRefresh: vm.load);
  }
}
