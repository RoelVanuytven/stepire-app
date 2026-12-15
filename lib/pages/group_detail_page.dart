import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/viewmodels/group_walk_view_model.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/pages/group_walk_page.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/pages/group_form_page.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_service.dart';
import 'package:stepire_app/viewmodels/group_detail_view_model.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/group_header_widget.dart';
import 'package:stepire_app/widgets/group_members_widget.dart';
import 'package:stepire_app/widgets/group_membership_button_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';

/// Scherm met één groep: haar leden, aansluiten of verlaten, en voor de
/// eigenaar aanpassen en verwijderen (met bevestiging).
class GroupDetailPage extends StatefulWidget {
  const GroupDetailPage({
    super.key,
    required this.groupId,
    required this.groupService,
  });

  /// De groep.
  final String groupId;

  /// Om de groep op te halen en te wijzigen.
  final GroupService groupService;

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  late final GroupDetailViewModel _viewModel = GroupDetailViewModel(
    groupService: widget.groupService,
    groupId: widget.groupId,
  )..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _edit(Group group) async {
    final Group? updated = await Navigator.of(context).push<Group>(
      MaterialPageRoute(
        builder: (_) =>
            GroupFormPage(groupService: widget.groupService, group: group),
      ),
    );
    if (updated != null) _viewModel.replace(updated);
  }

  Future<void> _delete(Group group) async {
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool confirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Groep verwijderen?',
      message:
          '"${group.name}" verdwijnt voor alle ${group.memberCount} leden. '
          'Dit kan je niet ongedaan maken.',
      confirmLabel: 'Verwijderen',
      isDestructive: true,
    );
    if (!confirmed) return;
    await _run(messenger, () async {
      await _viewModel.delete();
      messenger.showSnackBar(const SnackBar(content: Text('Groep verwijderd')));
      navigator.pop(true);
    });
  }

  Future<void> _leave(Group group) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool confirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Groep verlaten?',
      message: 'Je kan later altijd opnieuw aansluiten bij "${group.name}".',
      confirmLabel: 'Verlaten',
    );
    if (!confirmed) return;
    await _run(messenger, _viewModel.leave);
  }

  Future<void> _join() => _run(ScaffoldMessenger.of(context), _viewModel.join);

  /// Start (of opent de lopende) groepswandeling van deze groep.
  Future<void> _startGroupWalk(Group group) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final GroupWalkViewModel walk = GroupWalkViewModel(
      groupWalkService: GroupWalkService(
        apiClient: AuthScopeWidget.read(context).apiClient,
      ),
    );
    if (!await walk.start(group.groupId)) {
      messenger.showSnackBar(SnackBar(content: Text(walk.errorMessage ?? '')));
      walk.dispose();
      return;
    }
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => GroupWalkPage(viewModel: walk)),
    );
  }

  /// Voert een actie uit en toont een fout als melding onderaan.
  Future<void> _run(
    ScaffoldMessengerState messenger,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on ApiException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final Group? group = _viewModel.group;
        return Scaffold(
          appBar: AppBar(
            title: Text(group?.name ?? 'Groep'),
            actions: [
              if (group != null && group.isOwner) ...[
                IconButton(
                  tooltip: 'Aanpassen',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(group),
                ),
                IconButton(
                  tooltip: 'Verwijderen',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(group),
                ),
              ],
            ],
          ),
          body: SafeArea(child: _body(group)),
        );
      },
    );
  }

  Widget _body(Group? group) {
    if (_viewModel.isLoading && group == null) {
      return const LoadingWidget(label: 'Groep laden…');
    }
    if (group == null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Groep niet geladen',
        message: _viewModel.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: _viewModel.load,
        isError: true,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        GroupHeaderWidget(group: group),
        const SizedBox(height: AppSpacing.lg),
        GroupMembershipButtonWidget(
          group: group,
          isBusy: _viewModel.isBusy,
          onJoin: _join,
          onLeave: () => _leave(group),
        ),
        if (group.isMember) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => _startGroupWalk(group),
            icon: const Icon(Icons.groups),
            label: const Text('Start groepswandeling'),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        GroupMembersWidget(members: group.members),
      ],
    );
  }
}
