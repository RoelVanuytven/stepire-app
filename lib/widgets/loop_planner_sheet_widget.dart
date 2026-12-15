import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/loop_goal.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/viewmodels/loop_planner_view_model.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/loop_goal_input_widget.dart';
import 'package:stepire_app/widgets/loop_tile_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';

/// Onderblad "Plan een lus": uitleg, zoeken op afstand (vrij, ook met een
/// komma) of op een puntendoel, en een van de 3 beste lussen aantikken.
/// Laden, fout, leeg en gevuld.
class LoopPlannerSheetWidget extends StatelessWidget {
  const LoopPlannerSheetWidget({
    super.key,
    required this.viewModel,
    required this.onSelected,
  });

  /// De lusplanner.
  final LoopPlannerViewModel viewModel;

  /// Een lus is gekozen.
  final ValueChanged<PlannedLoop> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Plan een lus', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Een wandeling die terugkomt waar je nu staat, langs straten '
              'van het spel. Kies hoe lang ze mag zijn, of hoeveel punten je '
              'minstens wilt halen. De punten zijn een schatting: nieuwe '
              'straten tellen dubbel, weer- en groepsbonus komen er nog bij.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            LoopGoalInputWidget(
              goal: viewModel.goal,
              valueText: viewModel.valueText,
              presets: viewModel.goal == LoopGoal.distance
                  ? LoopPlannerViewModel.lengths
                  : LoopPlannerViewModel.pointGoals,
              errorText: viewModel.inputError,
              onGoalChanged: viewModel.changeGoal,
              onSubmitted: viewModel.submit,
              onPreset: viewModel.goal == LoopGoal.distance
                  ? viewModel.changeLength
                  : viewModel.changePointsGoal,
            ),
            const SizedBox(height: AppSpacing.md),
            _content(theme),
          ],
        ),
      ),
    );
  }

  Widget _content(ThemeData theme) {
    if (viewModel.isLoading) {
      return const SizedBox(
        height: AppSpacing.xxl * 4,
        child: LoadingWidget(label: 'Lussen berekenen…'),
      );
    }
    if (viewModel.errorMessage != null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Geen lussen berekend',
        message: viewModel.errorMessage,
        isError: true,
      );
    }
    if (viewModel.loops.isEmpty) {
      return const MessageWidget(
        icon: Icons.route,
        title: 'Geen lus gevonden',
        message: 'Hier liggen te weinig straten van het spel.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (viewModel.noLoopReachesGoal)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'Geen lus tot 15 km haalt ${viewModel.minPoints} punten. '
              'Deze komen het dichtst in de buurt:',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        for (final PlannedLoop loop in viewModel.loops)
          LoopTileWidget(
            loop: loop,
            shortBy: viewModel.reachesGoal(loop)
                ? null
                : viewModel.minPoints - loop.expectedPoints,
            onTap: () => onSelected(loop),
          ),
      ],
    );
  }
}
