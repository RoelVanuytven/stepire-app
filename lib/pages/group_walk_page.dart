import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group_walk.dart';
import 'package:stepire_app/pages/record_walk_page.dart';
import 'package:stepire_app/viewmodels/group_walk_view_model.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/group_walk_code_widget.dart';
import 'package:stepire_app/widgets/group_walk_participants_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Scherm Groepswandeling: QR-code en code om mee te doen, wie meewandelt en
/// wie aanwezig is, en de knop om je wandeling te starten. Wie de
/// groepswandeling startte, kan ze afsluiten.
class GroupWalkPage extends StatefulWidget {
  const GroupWalkPage({super.key, required this.viewModel});

  /// De groepswandeling (al gestart of gevonden met de code).
  final GroupWalkViewModel viewModel;

  @override
  State<GroupWalkPage> createState() => _GroupWalkPageState();
}

class _GroupWalkPageState extends State<GroupWalkPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.startAutoRefresh();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _record(GroupWalk walk) async {
    await RecordWalkPage.open(context, groupWalk: walk);
    if (mounted) await widget.viewModel.refresh();
  }

  Future<void> _end() async {
    final bool confirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Groepswandeling afsluiten?',
      message:
          'Daarna kan niemand nog meedoen met deze code. Wandelingen die al '
          'bezig zijn, tellen gewoon mee.',
      confirmLabel: 'Afsluiten',
    );
    if (confirmed) await widget.viewModel.end();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final GroupWalk walk = widget.viewModel.walk!;
        return Scaffold(
          appBar: AppBar(title: Text(walk.groupName)),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: widget.viewModel.refresh,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (walk.isOpen)
                    GroupWalkCodeWidget(walk: walk)
                  else
                    Text(
                      'Deze groepswandeling is afgesloten.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  GroupWalkParticipantsWidget(walk: walk),
                  if (widget.viewModel.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      widget.viewModel.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  if (walk.isOpen)
                    PrimaryButtonWidget(
                      label: 'Start mijn wandeling',
                      icon: Icons.directions_walk,
                      onPressed: () => _record(walk),
                    ),
                  if (walk.isOpen && walk.isHost) ...[
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton(
                      onPressed: widget.viewModel.isBusy ? null : _end,
                      child: const Text('Groepswandeling afsluiten'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
